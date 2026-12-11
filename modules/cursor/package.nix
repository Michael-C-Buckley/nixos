# Nordzy cursors is a closure of ~900MB and I use exactly 1 of them
# This derivation just extracts and re-derives the 1 white cursor
{ runCommand, nordzy-cursor-theme }:
runCommand "nordzy-cursor-white" { meta.description = "Nordzy Cursor - White"; } ''
  mkdir -p $out/share/icons
  cp -r ${nordzy-cursor-theme}/share/icons/Nordzy-cursors-white $out/share/icons/
  cp -r ${nordzy-cursor-theme}/share/icons/Nordzy-hyprcursors-white $out/share/icons/
''
