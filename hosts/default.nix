# Each host directory holds its entry point: nixos.nix for NixOS, finix.nix
# for Finix. T14g5 has both, as t14 and t14f.
#
# Every host gets every feature, preset and user module through `default`,
# and turns on what it needs with options.
{
  self,
  inputs,
  nixosModules,
  finixModules,
  ...
}:
let
  specialArgs = { inherit inputs; };
  system = "x86_64-linux";
  mkNixosHost =
    hostname:
    {
      modules ? [ ],
      dir ? hostname,
    }:
    inputs.nixpkgs.lib.nixosSystem {
      pkgs = self.legacyPackages.${system};
      inherit specialArgs;
      modules = [
        nixosModules.default
        (./. + "/${dir}/nixos.nix")
        {
          networking.hostName = hostname;
          custom.users = {
            michael.enable = true;
            shawn.enable = true;
          };
        }
      ]
      ++ modules;
    };
  mkFinixHost =
    hostname:
    {
      dir ? hostname,
    }:
    inputs.finix.lib.finixSystem {
      inherit (inputs.nixpkgs) lib;
      inherit specialArgs;
      modules = [
        finixModules.default
        (./. + "/${dir}/finix.nix")
        {
          networking.hostName = hostname;
          nixpkgs.pkgs = self.legacyPackages.${system};
          custom.users.michael.enable = true;
        }
      ];
    };
in
builtins.mapAttrs mkNixosHost {
  x570 = { };
  t14.dir = "t14g5";
  b550 = { };
  tungsten = { };
}
// builtins.mapAttrs mkFinixHost {
  t14f.dir = "t14g5";
  finix = { };
  finix-vm = { };
}
