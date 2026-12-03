{ pkgs, ... }:
{
  packages =
    import ./_packages.nix pkgs
    ++ (with pkgs; [
      ddcutil
      alacritty.terminfo
      kitty.terminfo
      ghostty.terminfo
      tmux.terminfo
    ])
    ++ [
      pkgs.localFish
    ];
}
