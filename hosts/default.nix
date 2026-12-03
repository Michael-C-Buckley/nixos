# Each host directory holds its entry point: nixos.nix for NixOS, finix.nix
# for Finix. T14g5 has both, as t14 and t14f.
{
  self,
  inputs,
  nixosModules,
  finixModules,
  hjemModules,
  ...
}:
let
  specialArgs = {
    inherit
      inputs
      nixosModules
      finixModules
      hjemModules
      ;
  };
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
        (./. + "/${dir}/nixos.nix")
        {
          networking.hostName = hostname;
          hjem.users.michael.imports = [
            ../presets/base/hjem.nix
            ../users/michael/hjem.nix
          ];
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
        (./. + "/${dir}/finix.nix")
        {
          networking.hostName = hostname;
          nixpkgs.pkgs = self.legacyPackages.${system};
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
