# Each host directory holds its nixos.nix entry point.
#
# Every host gets every feature, preset and user module through `default`,
# and turns on what it needs with options.
{
  self,
  inputs,
  nixosModules,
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
in
builtins.mapAttrs mkNixosHost {
  x570 = { };
  t14.dir = "t14g5";
  b550 = { };
  tungsten = { };
}
