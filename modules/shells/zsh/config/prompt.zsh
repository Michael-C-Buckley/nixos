# Native counterpart of fish/config/starship_prompt.fish.
autoload -Uz add-zsh-hook add-zle-hook-widget
zmodload zsh/datetime
zmodload zsh/zselect
zmodload zsh/parameter
setopt prompt_percent
unsetopt prompt_subst prompt_bang
RPROMPT=''

# All Git work runs in a process substitution. Send just one formatted line
# back to ZLE, regardless of how many files changed.
_prompt_git() {
    emulate -L zsh
    local -a info
    info=("${(@f)$(command git rev-parse --show-toplevel --absolute-git-dir)}") || return
    local root=$info[1] gitdir=$info[2] dir=${PWD:A}
    if [[ $dir == "$root" ]]; then
        dir=${root:t}
    else
        dir=${dir#"$root"/}
    fi

    local line branch oid dirty conflicts ahead behind stash state
    command git --no-optional-locks status --porcelain=v2 --branch --show-stash |
    while IFS= read -r line; do
        case $line in
            '# branch.oid '*) oid=${line##* } ;;
            '# branch.head '*) branch=${line#\# branch.head } ;;
            '# branch.ab '*)
                ahead=${${line#*+}%% *}
                behind=${line##*-} ;;
            '# stash '*) stash=' %F{cyan}≡%f' ;;
            '# '*) ;;
            'u '*) dirty='*'; conflicts=';' ;;
            *) dirty='*' ;;
        esac
    done
    [[ $pipestatus[1] == 0 && -n $branch ]] || return 1
    [[ $branch == '(detached)' ]] && branch=${oid[1,7]}

    local view="%F{cyan}${(V)dir//\%/%%}%f %F{blue}git:(%F{red}${(V)branch//\%/%%}%F{blue})%f"
    [[ -n $dirty ]] && view+="%F{218}$dirty$conflicts%f"
    [[ $ahead == <1-> ]] && view+=" %F{cyan}⇡$ahead%f"
    [[ $behind == <1-> ]] && view+=" %F{cyan}⇣$behind%f"
    view+=$stash

    if [[ -d $gitdir/rebase-merge || -d $gitdir/rebase-apply ]]; then
        state=REBASING
        if [[ -r $gitdir/rebase-merge/msgnum && -r $gitdir/rebase-merge/end ]]; then
            state+=" $(<$gitdir/rebase-merge/msgnum)/$(<$gitdir/rebase-merge/end)"
        fi
    elif [[ -f $gitdir/MERGE_HEAD ]]; then
        state=MERGING
    elif [[ -f $gitdir/CHERRY_PICK_HEAD ]]; then
        state=CHERRY-PICKING
    elif [[ -f $gitdir/REVERT_HEAD ]]; then
        state=REVERTING
    elif [[ -f $gitdir/BISECT_LOG ]]; then
        state=BISECTING
    fi
    [[ -n $state ]] && view+=" %F{8}(${(V)state//\%/%%})%f"
    print -r -- "$view"
}

_prompt_git_start() {
    (( $+commands[git] && ! ${+_prompt_fd} )) || return 0
    _prompt_git_pwd=$PWD
    exec {_prompt_fd}< <(
        local interval=${prompt_refresh_interval:-5}
        while true; do
            # An empty line clears a cached repo if it went away.
            _prompt_git || { print; break; }
            [[ $interval == <1-> ]] || break
            # Wait for the next poll or for ZLE to close its end of the pipe.
            zselect -t $(( 100 * interval )) -r 1
            (( $? == 1 )) || break
        done </dev/null 2>/dev/null
    )
    zle -F $_prompt_fd _prompt_git_done
}

_prompt_git_close() {
    if (( ${+_prompt_fd} )); then
        zle -F $_prompt_fd
        exec {_prompt_fd}<&-
        unset _prompt_fd
    fi
}

_prompt_git_done() {
    local result
    if ! IFS= read -r -u "$1" result; then
        _prompt_git_close
        return 0
    fi
    [[ $_prompt_git_pwd == "$PWD" ]] || return 0

    if [[ $result != "$_prompt_repo" ]]; then
        _prompt_repo=$result
        _prompt_render
        zle reset-prompt
        zle -R
    fi
}

_prompt_render() {
    emulate -L zsh
    setopt extended_glob
    local directory='%F{cyan}%~%f'
    local left="$_prompt_host${_prompt_repo:-$directory}$_prompt_duration"
    local right="$_prompt_nix%F{8}%D{%H:%M:%S}%f"
    # Measure rendered columns without color codes, including wide characters.
    local text="$left$right"
    text=${(%)text}
    text=${text//$'\e'\[[0-9\;]#m/}
    local -i gap=$(( COLUMNS - ${(m)#text} ))
    if (( gap > 0 )); then
        left+="${(l:gap:: :):-}$right"
    elif (( COLUMNS > 1 )); then
        # Keep the branch and status visible on narrow terminals.
        left="%$(( COLUMNS - 1 ))<…<$left%<<"
    fi
    PROMPT="$left"$'\n'"$_prompt_bottom"
}

_prompt_preexec() {
    _prompt_started=$EPOCHREALTIME
}

_prompt_precmd() {
    local -i ret=$? seconds=0
    # Ctrl-C can bypass line-finish.
    _prompt_git_close
    if [[ -n $_prompt_started ]]; then
        (( seconds = EPOCHREALTIME - _prompt_started ))
        unset _prompt_started
    fi
    _prompt_duration=''
    if (( seconds >= 2 )); then
        local duration="$(( seconds % 60 ))s"
        (( seconds >= 60 )) && duration="$(( seconds / 60 ))m $duration"
        _prompt_duration=" %F{yellow}$duration%f"
    fi

    [[ $PWD == "$_prompt_git_pwd" ]] || _prompt_repo=''
    _prompt_host=''
    if [[ -n $SSH_CONNECTION || -n $SSH_CLIENT || -n $SSH_TTY ]]; then
        _prompt_host='%F{green}%n@%f%F{71}%m:%f'
    elif (( EUID == 0 )); then
        _prompt_host='%F{red}%n%f '
    fi
    case $IN_NIX_SHELL in
        pure) _prompt_nix='%F{green}✱%f ' ;;
        impure) _prompt_nix='%F{yellow}✱%f ' ;;
        '') _prompt_nix='' ;;
        *) _prompt_nix='%F{red}✱%f ' ;;
    esac

    _prompt_bottom=''
    local battery capacity
    for battery in /sys/class/power_supply/BAT*(N); do
        [[ -r $battery/capacity && -r $battery/status ]] || continue
        capacity=$(<$battery/capacity)
        if [[ $capacity == <0-10> && $(<$battery/status) == Discharging ]]; then
            _prompt_bottom="%F{red}${capacity}%%%f "
            break
        fi
    done
    local -i count=${#jobstates}
    (( count )) && _prompt_bottom+="%B%F{12}✦${count:#1}%f%b "
    if [[ -n $container || -f /.dockerenv || -f /run/.containerenv ]]; then
        _prompt_bottom+='%F{blue}⬢ %m%f '
    fi
    local venv=${VIRTUAL_ENV:t}
    [[ -n $venv ]] || venv=$CONDA_DEFAULT_ENV
    [[ -n $venv ]] && _prompt_bottom+="%F{8}${(V)venv//\%/%%}%f "
    local color=green
    (( ret )) && color=red
    _prompt_bottom+="%B%F{$color}❯%f%b "
    _prompt_render
}

_prompt_line_init() {
    [[ $CONTEXT == start ]] && _prompt_git_start
    return 0
}

_prompt_line_finish() {
    [[ $CONTEXT == start ]] || return 0
    # Drop the previous pipe before another command can change directories.
    _prompt_git_close
    # Collapse the prompt in scrollback, keeping the command itself.
    local PROMPT='%F{8}❯%f '
    zle reset-prompt
    zle -R
}

add-zsh-hook preexec _prompt_preexec
add-zsh-hook precmd _prompt_precmd
add-zle-hook-widget line-init _prompt_line_init
add-zle-hook-widget line-finish _prompt_line_finish
