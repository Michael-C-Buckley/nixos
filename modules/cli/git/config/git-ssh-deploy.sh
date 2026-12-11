#!/usr/bin/env bash
set -euo pipefail

# The session puts this launcher first on PATH. Preserve the SSH client that
# ordinary calls would otherwise find, including when PATH contains symlinks.
IFS=: read -r -a ssh_search_path <<<"$PATH"
ssh_client=${git_deploy_fallback_ssh:-/usr/bin/ssh}
for directory in "${ssh_search_path[@]}"; do
	candidate=${directory:-.}/ssh
	if [[ -f $candidate && -x $candidate && ! $candidate -ef $0 ]]; then
		ssh_client=$candidate
		break
	fi
done

deploy_identity() {
	local LC_ALL=C
	local request owner repository identity
	# Git and gitoxide may send these options before the destination.
	while [[ ( ${1:-} == -o && ${2:-} == SendEnv=GIT_PROTOCOL ) ||
		( ${1:-} == -p && ${2:-} == 22 ) ]]; do
		shift 2
	done
	[[ $# -gt 1 && ${1,,} == git@github.com ]] || return 1
	shift
	# Git passes one remote command argument. Gitoxide passes the command and
	# quoted path separately. The accepted path fits both forms.
	request=$*
	[[ $request =~ ^git-(upload|receive)-pack\ \'/?([a-zA-Z0-9_-]+)/([a-zA-Z0-9_.-]+)\'$ ]] || return 1
	owner=${BASH_REMATCH[2],,}
	repository=${BASH_REMATCH[3],,}
	repository=${repository%.git}
	[[ $repository != '' && $repository != . && $repository != .. ]] || return 1
	identity=$HOME/.ssh/deploy-keys/$owner/$repository
	[[ -f $identity || -f $identity.pub ]] || return 1
	printf '%s\n' "$identity"
}

agent_has_identity() {
	local key_type='' key_blob='' agent_keys agent_type agent_blob
	IFS=$' \t\r' read -r key_type key_blob _ 2>/dev/null <"$1" || true
	[[ -n $key_type && -n $key_blob ]] || return 1
	agent_keys=$("${git_deploy_ssh_add:-ssh-add}" -L 2>/dev/null) || return 1
	while read -r agent_type agent_blob _; do
		if [[ $agent_type == "$key_type" && $agent_blob == "$key_blob" ]]; then
			return 0
		fi
	done <<<"$agent_keys"
	return 1
}

# Keep Git's stdin, stdout and remote stderr connected throughout the transfer.
# -E captures only local SSH diagnostics, so remote output cannot trigger a retry.
try_identity() {
	local status diagnostic
	if "$ssh_client" -E "$ssh_log" -F /dev/null -o StrictHostKeyChecking=yes \
		-o IdentitiesOnly=yes -o IdentityFile=none -o PreferredAuthentications=publickey "$@"; then
		status=0
	else
		status=$?
	fi
	cat "$ssh_log" >&2
	[[ $status == 255 ]] || exit "$status"
	diagnostic=$(tail -n 1 "$ssh_log")
	diagnostic=${diagnostic%$'\r'}
	[[ ${diagnostic,,} == *"@github.com: permission denied ("*")." ]] || exit "$status"
	: >"$ssh_log"
}

if identity=$(deploy_identity "$@"); then
	ssh_log=$(mktemp)
	trap 'rm -f -- "$ssh_log"' EXIT
	if [[ -f $identity && -r $identity ]]; then
		try_identity -o IdentityAgent=none -i "$identity" "$@"
	fi
	if [[ -f $identity.pub && -r $identity.pub ]]; then
		if agent_has_identity "$identity.pub"; then
			try_identity -i "$identity.pub" "$@"
		fi
	elif [[ -f $identity && -r $identity && -n ${SSH_AUTH_SOCK:-} ]]; then
		# OpenSSH can identify an agent key from the private file's public half.
		try_identity -o BatchMode=yes -i "$identity" "$@"
	fi
	rm -f -- "$ssh_log"
	trap - EXIT
fi
exec "$ssh_client" "$@"
