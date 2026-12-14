{
  config,
  inputs,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  pwStore = if config.services.oo7.enable then "gnome-libsecret" else "basic";
in
{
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
      rio
      imv
      xarchiver
      ffmpegthumbnailer
      nix-tree
      jq
      yq
      curl
      zathura
      ;
    beer = pkgs.localBeer;
    ns = pkgs.localNs;
    # Use the appropriate password store
    helium-widevine = inputs.helium.packages.${system}.helium-widevine.override {
      commandLineArgs = "--password-store=${pwStore}";
    };
  };
}
