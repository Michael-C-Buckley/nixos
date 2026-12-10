# Each host directory holds its nixos.nix entry point.
#
# Lamina composes migrated features alongside the legacy modules.
{
  self,
  inputs,
  legacyHostModule,
  featureFiles,
  ...
}:
let
  system = "x86_64-linux";
  mkNixosHost =
    hostname:
    {
      modules ? [ ],
      dir ? hostname,
    }:
    inputs.lamina.lib.mkHost hostname {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = featureFiles;
      nixosSystem =
        laminaArgs:
        inputs.nixpkgs.lib.nixosSystem {
          inherit (laminaArgs) specialArgs;
          pkgs = self.legacyPackages.${system};
          modules = [
            legacyHostModule
            (./. + "/${dir}/nixos.nix")
            {
              networking.hostName = hostname;
              custom.users = {
                michael.enable = true;
                shawn.enable = true;
              };
            }
          ]
          ++ laminaArgs.modules
          ++ modules;
        };
    };
in
builtins.mapAttrs mkNixosHost {
  x570 = { };
  t14.dir = "t14g5";
  b550 = { };
  tungsten = { };
}
