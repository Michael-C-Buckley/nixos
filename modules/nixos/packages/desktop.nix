{ inputs, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) system;
in
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      cage
      pcmanfm
      pavucontrol
      wavemon
      gparted
      kitty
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
    inherit (inputs.beer.packages.${system}) beer;
    ns = pkgs.callPackage ../../../packages/ns { };
    # This is to ensure that oo7 is used
    helium-widevine = inputs.helium.packages.${system}.helium-widevine.override {
      commandLineArgs = "--password-store=gnome-libsecret";
    };
  };
}
