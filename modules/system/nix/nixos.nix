let
  nixosModule =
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
      # TODO: fix relative pathing
      pinnedNix = import ../../../lib/pinned-nix.nix { inherit lib; };
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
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

          trusted-substituters = [
            "https://michael-buckley.snowstead.com/nix"
          ];

          trusted-public-keys = [
            "snowstead-1-156-01a25afb-55e9-715c-949d-5298230146d8:4vVfWF09Re6jiUsRARawa5bcrS+GMNXuDF7QQAI/6CY="
            "snowstead-1-156-01a2631a-d8b1-71b2-9083-db6ef9afde3b:0u7IzAeVE8PPpUvxOz2vedt26F9lCyg0giy3b358lAw="
          ];
        };
      };

    };
in
{
  tags = [ "base" ];

  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
