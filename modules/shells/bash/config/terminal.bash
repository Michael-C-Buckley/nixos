# shellcheck shell=bash disable=SC1003,SC2016
# OSC 7 for new tabs, OSC 133 for prompt navigation and command status.
_bash_terminal() {
    local LC_ALL=C c hex url i
    [[ ${_bash_started-} ]] && printf '\e]133;D;%s\e\\' "$1"
    for ((i=0; i<${#PWD}; i++)); do
        c=${PWD:i:1}
        if [[ $c == [[:alnum:]/._~-] ]]; then
            url+=$c
        else
            printf -v hex '%%%02X' "'$c"
            url+=$hex
        fi
    done
    printf '\e]7;file://%s%s\e\\\e]133;A\e\\' "$HOSTNAME" "$url"
}

if [[ ${BLE_VERSION-} ]]; then
    blehook PREEXEC+='_bash_started=${EPOCHREALTIME//[!0-9]/}'
else
    # A zero-length substring records the start time without a DEBUG trap.
    PS0+='${PS0:$((_bash_started=${EPOCHREALTIME//[!0-9]/})):0}'
fi
PS0+=$'\e]133;C\e\\'
