{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  experimental-features = [
    "nix-command"
    "flakes"
    "pipe-operators"
  ];
  pinnedNix = import ../../lib/pinned-nix.nix { inherit lib; };
in
{
  # nix.enable is on by default, so it can't say whether a host wants these
  options.custom.nix.enable = lib.mkEnableOption "my Nix settings and pinned registry";

  config = lib.mkIf config.custom.nix.enable {
    nix = pinnedNix inputs // {
      package = pkgs.nixVersions.latest;
      channel.enable = false;

      settings = {
        inherit experimental-features;
        trusted-users = [
          "@wheel"
          "root"
        ];
        allowed-users = [
          "@wheel"
          "root"
        ];

        nix-path = config.nix.nixPath;

        substituters = [ ];
      };
    };
  };
}
