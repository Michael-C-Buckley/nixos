# CLANKED: this segment was written with Opus-5.5 assistance to fix my shell
#
# Terminal integration: report the working directory (OSC 7) and mark prompts,
# commands, and exit codes (OSC 133), as Fish and Nushell do natively. Terminals
# use these to open tabs in the same directory, jump between prompts, and show
# command status. Terminals that inject their own zsh hooks through ZDOTDIR
# (beer, kitty) can't here, since the Nix wrapper sets ZDOTDIR.
if [[ $TERM != (dumb|linux) ]]; then
	_term_osc7() {
		emulate -L zsh
		local LC_ALL=C c hex url=
		# Percent-encode the path; terminals decode it and split OSC on `;`.
		for c in ${(s::)PWD}; do
			if [[ $c == [[:alnum:]/._~-] ]]; then
				url+=$c
			else
				printf -v hex '%%%02X' "'$c"
				url+=$hex
			fi
		done
		printf '\e]7;file://%s%s\e\\' "$HOST" "$url"
	}
	_term_precmd() {
		local ret=$?
		(( ${+_term_ran} )) && printf '\e]133;D;%s\e\\' $ret
		typeset -g _term_ran=1
		_term_osc7
		printf '\e]133;A\e\\'
	}
	_term_preexec() {
		printf '\e]133;C\e\\'
	}
	# First in line, so $? is still the command's exit status.
	precmd_functions=(_term_precmd ${precmd_functions:#_term_precmd})
	preexec_functions=(_term_preexec ${preexec_functions:#_term_preexec})
fi
