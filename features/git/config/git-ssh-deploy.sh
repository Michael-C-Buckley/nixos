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
	[[ $request =~ ^git-upload-pack\ \'/?([a-zA-Z0-9_-]+)/([a-zA-Z0-9_.-]+)\'$ ]] || return 1
	owner=${BASH_REMATCH[1],,}
	repository=${BASH_REMATCH[2],,}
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

if identity=$(deploy_identity "$@"); then
	agent_options=()
	if [[ ! -f $identity ]]; then
		identity=$identity.pub
		agent_has_identity "$identity" || exec "$ssh_client" "$@"
	elif "${git_deploy_ssh_keygen:-ssh-keygen}" -y -P '' -f "$identity" </dev/null >/dev/null 2>&1; then
		# Prefer a private key that can be used directly without a passphrase.
		agent_options=(-o IdentityAgent=none)
	fi
	# Isolate the chosen identity from other IdentityFiles and shared
	# connections. The default known_hosts files still verify the server.
	exec "$ssh_client" -F /dev/null -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
		-o IdentityFile=none "${agent_options[@]}" -i "$identity" "$@"
fi
exec "$ssh_client" "$@"
