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
  services.gvfs.enable = true;
  services.oo7.enable = lib.mkDefault true;

  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      cage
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
      rio
      imv
      ffmpegthumbnailer
      nix-tree
      jq
      yq
      curl
      zathura
      ;
    ns = pkgs.localNs;
    # Use the appropriate password store
    helium-widevine = inputs.helium.packages.${system}.helium-widevine.override {
      commandLineArgs = "--password-store=${pwStore}";
    };
  };
}
