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
	if [[ -f $identity ]]; then
		printf '%s\n' "$identity"
	elif [[ -f $identity.pub ]]; then
		printf '%s\n' "$identity.pub"
	else
		return 1
	fi
}

if identity=$(deploy_identity "$@"); then
	# Isolate the chosen identity from other IdentityFiles and shared
	# connections. The default known_hosts files still verify the server.
	exec "$ssh_client" -F /dev/null -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -i "$identity" "$@"
fi
exec "$ssh_client" "$@"
