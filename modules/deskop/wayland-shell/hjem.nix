{ pkgs, ... }:
{
  packages = with pkgs; [
    brightnessctl
    playerctl
    fuzzel
    mako
    awww
    wl-clipboard
    btop
    luciole
  ];
}
