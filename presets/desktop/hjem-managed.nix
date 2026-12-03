# The desktop home on a Nix-managed system, which provides the compositor and
# session services that a home on another distribution gets from it instead
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  on = lib.mkDefault true;
in
{
  options.custom.presets.desktop-managed.enable =
    lib.mkEnableOption "the desktop home preset on a Nix-managed system";

  config = lib.mkIf config.custom.presets.desktop-managed.enable {
    custom = {
      presets.desktop.enable = on;
      yubikey.enable = on;
    };
    programs.hyprland.enable = on;
    services.ssh-agent.enable = on;

    packages = [
      # Local Overlay
      pkgs.localGram

      inputs.hermes.packages.${system}.desktop
    ];
  };
}
