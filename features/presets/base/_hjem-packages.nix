pkgs:
import ./_packages.nix pkgs
++ (with pkgs; [
  ddcutil
  alacritty.terminfo
  ghostty.terminfo
  tmux.terminfo
])
++ [
  pkgs.localFish
]
