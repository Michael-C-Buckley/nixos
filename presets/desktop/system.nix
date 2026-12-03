{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  pwStore = if config.services.oo7.enable then "gnome-libsecret" else "basic";
in
{
  options.custom.presets.desktop.enable = lib.mkEnableOption "the desktop preset";

  config = lib.mkIf config.custom.presets.desktop.enable {
    environment.systemPackages = builtins.attrValues {
      inherit (pkgs)
        cage
        pcmanfm
        pavucontrol
        wavemon
        gparted
        nushell
        gammastep
        wireshark
        winbox
        kubectl
        talosctl
        signal-desktop
        codex
        mpv
        imv
        xarchiver
        ffmpegthumbnailer
        nix-tree
        jq
        yq
        curl
        zathura
        ;
      # TODO: logically separate if another x11 terminal would be needed on non-wayland
      inherit (inputs.beer.packages.${system}) beer;
      ns = pkgs.localNs;
      # Use the appropriate password store
      helium-widevine = inputs.helium.packages.${system}.helium-widevine.override {
        commandLineArgs = "--password-store=${pwStore}";
      };
    };
  };
}
