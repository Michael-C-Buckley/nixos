{
  config,
  inputs,
  lib,
  ...
}:
let
  # TODO: fix relative pathing
  pinned = import ../../../lib/pinned-nix.nix { inherit lib; } inputs;
in
{
  options.custom.nix.enable = lib.mkEnableOption "the pinned flake registry and NIX_PATH";

  config = lib.mkIf config.custom.nix.enable {
    environment.sessionVariables.NIX_PATH = "${lib.concatStringsSep ":" pinned.nixPath}\${NIX_PATH:+:$NIX_PATH}";
    xdg.config.files = {
      "nixpkgs/config.nix".text = ''
        { allowUnfree = true; }
      '';
      "nix/registry.json".text = builtins.toJSON {
        version = 2;
        flakes = lib.mapAttrsToList (name: entry: {
          from = {
            type = "indirect";
            id = name;
          };
          inherit (entry) to;
          exact = true;
        }) pinned.registry;
      };
    };
  };
}
