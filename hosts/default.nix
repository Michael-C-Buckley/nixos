# Each host directory holds its nixos.nix entry point.
#
# Lamina composes shared features alongside the presets and users.
{
  self,
  inputs,
  presetAndUserModules,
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
      tags ? [ ],
    }:
    inputs.lamina.lib.mkHost hostname {
      inherit system tags;
      specialArgs = { inherit inputs; };
      modules = featureFiles;
      nixosSystem =
        laminaArgs:
        inputs.nixpkgs.lib.nixosSystem {
          inherit (laminaArgs) specialArgs;
          pkgs = self.legacyPackages.${system};
          modules = [
            presetAndUserModules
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
  x570.tags = [ "desktop" ];
  t14 = {
    dir = "t14g5";
    tags = [ "desktop" ];
  };
  b550.tags = [ "server" ];
  tungsten = { };
}
