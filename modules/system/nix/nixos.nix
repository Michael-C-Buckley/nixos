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

          substituters = [ ];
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
