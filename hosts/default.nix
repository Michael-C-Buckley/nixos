# Each host directory holds its nixos.nix entry point.
#
# Lamina composes shared features alongside the presets and users.
{
  self,
  inputs,
  userModules,
  configurationFiles,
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
      modules = configurationFiles;
      nixosSystem =
        laminaArgs:
        inputs.nixpkgs.lib.nixosSystem {
          inherit (laminaArgs) specialArgs;
          pkgs = self.legacyPackages.${system};
          modules = [
            userModules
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
  x570.tags = [
    "base"
    "metal"
    "desktop"
  ];
  t14 = {
    dir = "t14g5";
    tags = [
      "base"
      "metal"
      "desktop"
    ];
  };
  b550.tags = [
    "base"
    "metal"
    "server"
  ];
  tungsten.tags = [
    "base"
    "libvirt-machine"
  ];
}
