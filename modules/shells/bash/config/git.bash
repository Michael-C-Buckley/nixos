# shellcheck shell=bash
# Register through Git's own wrapper so it still parses quoting and word breaks.
if ! declare -F __git_complete >/dev/null; then
    if declare -F _comp_load >/dev/null; then
        _comp_load git
    elif declare -F __load_completion >/dev/null; then
        __load_completion git
    fi
fi
declare -F __git_complete >/dev/null || return 0

# Git supplies words, cword and cur. Return failure for forms where
# Git should complete a revision, option, destination or another command.
# shellcheck disable=SC2154
_bash_git_paths() {
    (( cword >= 2 )) || return 1
    local sub=${words[1]} arg dequoted_word path
    case $sub in
        add|restore|diff|reset|rm|mv|clean|checkout) ;;
        *) return 1 ;;
    esac

    local staged=0 worktree=0 tracked=0 include_ignored=0 ignored_only=0 paths=0 keep_deleted=1
    local -a revisions=()
    local -A skip=()
    for arg in "${words[@]:2:cword-2}"; do
        if (( ! paths )) && [[ $arg == -* ]]; then
            case $sub:$arg in
                *:--) paths=1 ;;
                *:--pathspec-from-file*|restore:--source*|restore:-s*|diff:--no-index) return 1 ;;
                reset:--hard|reset:--soft|reset:--merge|reset:--keep) return 1 ;;
                restore:--staged|restore:-S|diff:--cached|diff:--staged) staged=1 ;;
                restore:--worktree|restore:-W) worktree=1 ;;
                restore:-SW|restore:-WS) staged=1; worktree=1 ;;
                add:--force|add:-f) include_ignored=1 ;;
                add:--update|add:-u|add:--patch|add:-p|add:--renormalize|add:--chmod=*) tracked=1 ;;
                add:--no-all|add:--ignore-removal) keep_deleted=0 ;;
                clean:-[!-]*)
                    [[ $arg == *x* ]] && include_ignored=1
                    [[ $arg == *X* ]] && ignored_only=1 ;;
            esac
            continue
        fi
        [[ $sub != mv ]] || return 1
        __git_dequote "$arg"
        if (( ! paths )); then
            case $sub in
                checkout) return 1 ;;
                diff|reset)
                    if command git rev-parse --verify --quiet --end-of-options "${dequoted_word}^{tree}" >/dev/null; then
                        revisions+=("$dequoted_word")
                        continue
                    fi ;;
            esac
        fi
        [[ ${dequoted_word#./} ]] && skip[${dequoted_word#./}]=1
    done
    (( paths )) || [[ $cur != -* ]] || return 1
    [[ $sub != checkout || $paths == 1 ]] || return 1
    [[ $(command git rev-parse --is-inside-work-tree 2>/dev/null) == true ]] || return 1

    local -a query=(ls-files -z)
    case $sub in
        add)
            query+=(--modified)
            (( tracked )) || query+=(--others)
            (( include_ignored )) || query+=(--exclude-standard) ;;
        clean)
            query+=(--others)
            (( include_ignored )) || query+=(--exclude-standard)
            (( ignored_only )) && query+=(--ignored) ;;
        checkout|rm|mv) query+=(--cached) ;;
        diff|reset|restore)
            query=(diff --relative --name-only -z)
            if [[ $sub == reset ]] || (( staged )); then
                query+=(--cached)
            fi
            query+=("${revisions[@]}") ;;
    esac

    # An empty result is meaningful. Don't let either editor fall back to
    # listing the contents of the current directory.
    compopt -o filenames +o nospace +o default +o bashdefault
    [[ ${BLE_VERSION-} ]] && compopt -o ble/no-default
    COMPREPLY=()
    __git_dequote "$cur"
    while IFS= read -r -d '' path; do
        [[ ! ${skip[$path]+set} ]] || continue
        (( keep_deleted )) || [[ -e $path || -L $path ]] || continue
        [[ $sub != mv || -e $path || -L $path ]] || continue
        skip[$path]=1
        [[ $paths == 0 && $path == -* || $dequoted_word == ./* ]] && path=./$path
        [[ ${BLE_VERSION-} || $path == "$dequoted_word"* ]] || continue
        COMPREPLY+=("$path")
    done < <(
        command git "${query[@]}" -- .
        if [[ $sub == restore ]] && (( staged && worktree )); then
            command git diff --relative --name-only -z -- .
        fi
    )
    return 0
}

_bash_git_complete() {
    _bash_git_paths || __git_main
}
__git_complete git _bash_git_complete
