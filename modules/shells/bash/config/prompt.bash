# shellcheck shell=bash
# Keep paths, branch names and environment names out of the PS1 program.
shopt -s promptvars extglob
_bash_reset=$'\e[0m'
_bash_cyan=$'\e[36m'
_bash_blue=$'\e[34m'
_bash_red=$'\e[31m'
_bash_gray=$'\e[90m'

_bash_git() {
    local -a info
    mapfile -t info < <(command git rev-parse --show-toplevel --absolute-git-dir)
    (( ${#info[@]} == 2 )) || return 1
    local root=${info[0]} gitdir=${info[1]} dir
    dir=$(pwd -P)
    if [[ $dir == "$root" ]]; then
        dir=${root##*/}
    else
        dir=${dir#"$root"/}
    fi

    local line branch oid dirty ahead behind stash state
    while IFS= read -r line; do
        case $line in
            '# branch.oid '*) oid=${line##* } ;;
            '# branch.head '*) branch=${line#\# branch.head } ;;
            '# branch.ab '*)
                ahead=${line#*+}
                ahead=${ahead%% *}
                behind=${line##*-} ;;
            '# stash '*) stash=' ≡' ;;
            '# '*) ;;
            'u '*) dirty='*;' ;;
            *) [[ $dirty ]] || dirty='*' ;;
        esac
    done < <(command git --no-optional-locks status --porcelain=v2 --branch --show-stash)
    [[ $branch ]] || return 1
    [[ $branch == '(detached)' ]] && branch=${oid:0:7}

    if [[ -d $gitdir/rebase-merge || -d $gitdir/rebase-apply ]]; then
        state=REBASING
        if [[ -r $gitdir/rebase-merge/msgnum && -r $gitdir/rebase-merge/end ]]; then
            state+=" $(<"$gitdir/rebase-merge/msgnum")/$(<"$gitdir/rebase-merge/end")"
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

    printf '%s%s %sgit:(%s%s%s)' "$_bash_cyan" "${dir//[[:cntrl:]]/?}" \
        "$_bash_blue" "$_bash_red" "$branch" "$_bash_blue"
    [[ $dirty ]] && printf '\e[38;5;218m%s' "$dirty"
    printf '%s' "$_bash_cyan"
    [[ $ahead == [1-9]* ]] && printf ' ⇡%s' "$ahead"
    [[ $behind == [1-9]* ]] && printf ' ⇣%s' "$behind"
    printf '%s' "$stash"
    [[ $state ]] && printf '%s (%s)' "$_bash_gray" "${state//[[:cntrl:]]/?}"
    printf '%s' "$_bash_reset"
}

_bash_render_top() {
    local dir=$PWD
    if [[ $dir == "$HOME" || $dir == "$HOME/"* ]]; then
        dir="~${dir#"$HOME"}"
    fi
    local directory="$_bash_cyan${dir//[[:cntrl:]]/?}$_bash_reset"
    local left="$_bash_host${_bash_repo:-$directory}$_bash_duration"
    local clock nix ret
    printf -v clock '%(%H:%M:%S)T' -1
    case ${IN_NIX_SHELL-} in
        pure) nix=$'\e[32m✱ ' ;;
        impure) nix=$'\e[33m✱ ' ;;
        '') ;;
        *) nix=$'\e[31m✱ ' ;;
    esac
    local right="$nix$_bash_gray$clock$_bash_reset"
    local sgr=$'\e''\[+([0-9;])m'
    local plain=${left//$sgr/} suffix=${right//$sgr/}
    local width=${#plain} cols=${COLUMNS:-80}
    if [[ ${BLE_VERSION-} ]]; then
        ble/util/s2w "$plain"
        width=$ret
    fi
    local gap=$((cols - width - ${#suffix}))
    if (( gap > 0 )); then
        printf -v _bash_top '%s%*s%s' "$left" "$gap" '' "$right"
    elif (( width >= cols && cols > 2 )); then
        _bash_top="…${plain: -cols+2}"
    else
        _bash_top=$left
    fi
}

# Keep a short prompt in scrollback.
if [[ ${_bash_has_flyline-} ]]; then
    PS1_FINAL='\[\e[90m\]❯\[\e[0m\] '
elif [[ ${BLE_VERSION-} ]]; then
    bleopt prompt_ps1_final='\[\e[90m\]❯\[\e[0m\] '

    # Leave a short prompt in scrollback even when no command was submitted.
    function ble/widget/bash-accept-line {
        if [[ $_ble_edit_str ]]; then
            ble/widget/accept-single-line-or-newline
        else
            ble/widget/external-command 'printf "\033[90m❯\033[0m\n"'
        fi
    }
    ble-bind -m emacs -f RET bash-accept-line
    ble-bind -m emacs -f C-m bash-accept-line
fi

# ble.sh's deferred prompt helper runs the worker off the input path. Its
# callback runs on the editor thread and invalidates just the prompt.
if [[ ${BLE_VERSION-} ]] && ble-import contrib/prompt-defer; then
    _bash_git_file=${_ble_base_run:?}/$$.git
    function ble/contrib/prompt-defer:_bash_git/clear { _bash_repo=; }
    function ble/contrib/prompt-defer:_bash_git/worker {
        _bash_git >| "$_bash_git_file" 2>/dev/null
    }
    function ble/contrib/prompt-defer:_bash_git/callback {
        local result
        result=$(<"$_bash_git_file")
        if [[ $result != "$_bash_repo" ]]; then
            _bash_repo=$result
            _bash_render_top
        fi
        local interval=${prompt_refresh_interval:-5}
        if [[ $_bash_repo && $interval =~ ^[1-9][0-9]*$ ]]; then
            ble/util/idle.push --sleep="${interval}000" _bash_git_refresh
        fi
    }
    _bash_git_refresh() {
        ble/contrib/prompt-defer/submit _bash_git "$PWD" "$EPOCHREALTIME" cooling=0:sync=0
        # When the timer fired in the idle loop, give its new file watcher
        # a turn even if there is no further keyboard input.
        if ble/util/is-running-in-idle; then
            ble/util/idle.push --sleep=20 :
        fi
    }
    function ble/prompt/backslash:bash-top {
        ble/prompt/unit/add-hash "\$_bash_top"
        ble/prompt/print "$_bash_top"
    }
    bleopt exec_errexit_mark= exec_elapsed_enabled=0
fi

_bash_prompt() {
    local status=$? seconds=0
    _bash_terminal "$status"
    if [[ ${_bash_started-} ]]; then
        seconds=$(( (${EPOCHREALTIME//[!0-9]/} - _bash_started) / 1000000 ))
        unset _bash_started
    fi
    _bash_duration=
    if (( seconds >= 2 )); then
        local duration="$((seconds % 60))s"
        (( seconds >= 60 )) && duration="$((seconds / 60))m $duration"
        _bash_duration=$' \e[33m'"$duration$_bash_reset"
    fi
    _bash_host=
    if [[ $SSH_CONNECTION || $SSH_CLIENT || $SSH_TTY ]]; then
        _bash_host=$'\e[32m'"$USER@"$'\e[38;5;71m'"${HOSTNAME%%.*}:$_bash_reset"
    elif (( EUID == 0 )); then
        _bash_host="${_bash_red}root$_bash_reset "
    fi

    if declare -F _bash_git_refresh >/dev/null; then
        ble/util/idle.cancel _bash_git_refresh
        _bash_git_refresh
        PS1='\q{bash-top}\n'
    else
        _bash_repo=$(_bash_git 2>/dev/null)
        PS1='${_bash_top}\n'
    fi
    _bash_render_top

    local battery capacity jobs count venv=${VIRTUAL_ENV##*/}
    for battery in /sys/class/power_supply/BAT*; do
        [[ -r $battery/capacity && -r $battery/status ]] || continue
        capacity=$(<"$battery/capacity")
        if [[ $capacity =~ ^([0-9]|10)$ && $(<"$battery/status") == Discharging ]]; then
            PS1+="\[\e[31m\]$capacity%\[\e[0m\] "
            break
        fi
    done
    jobs=$(jobs -p)
    if [[ $jobs ]]; then
        count=${jobs//[!$'\n']/}
        count=$((${#count} + 1))
        (( count == 1 )) && count=
        PS1+="\[\e[1;94m\]✦$count\[\e[0m\] "
    fi
    if [[ $container || -f /.dockerenv || -f /run/.containerenv ]]; then
        PS1+='\[\e[34m\]⬢ \h\[\e[0m\] '
    fi
    _bash_venv=${venv:-$CONDA_DEFAULT_ENV}
    _bash_venv=${_bash_venv//[[:cntrl:]]/?}
    [[ $_bash_venv ]] && PS1+='\[\e[90m\]${_bash_venv}\[\e[0m\] '
    if (( status )); then
        PS1+='\[\e[1;31m\]❯\[\e[0m\] '
    else
        PS1+='\[\e[1;32m\]❯\[\e[0m\] '
    fi
}
PROMPT_COMMAND+=(_bash_prompt)
