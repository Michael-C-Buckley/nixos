#!/usr/bin/env bash

# Region screenshot that includes windows hidden by no_screen_share rules.
# The region is picked while redaction is still active; the rules are lifted
# only for the grim capture, so a running screen share sees them for at most
# that one frame.
# writeShellApplication supplies Bash strict mode and the required tools.

geometry=$(slurp) || exit 0 # selection cancelled

umask 077 # the image may contain private windows
file="/tmp/screenshot-private-$(date +%Y%m%d-%H%M%S).png"

set_private_rules() {
	[[ $(hyprctl eval "PrivateCapture.set_enabled($1)") == ok ]]
}

restore() {
	if ! set_private_rules true; then
		notify-send -u critical "Screen-share redaction NOT restored" \
			"Run: hyprctl eval 'PrivateCapture.set_enabled(true)'"
		return 1
	fi
}
trap restore EXIT

set_private_rules false
grim -c -g "$geometry" "$file"
trap - EXIT
restore

wl-copy --type image/png <"$file"
notify-send -i "$file" "Private screenshot saved" "$file"
