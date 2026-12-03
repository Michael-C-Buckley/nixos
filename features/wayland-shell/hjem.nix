{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ../beer/hjem.nix ];

  options.custom.wayland-shell.enable = lib.mkEnableOption "desktop tools for compositors without a shell";

  config = lib.mkIf config.custom.wayland-shell.enable {
    custom.beer.enable = lib.mkDefault true;

    packages = with pkgs; [
      fuzzel
      mako
      awww
      grim
      slurp
      wl-clipboard
      btop
    ];
  };
}
