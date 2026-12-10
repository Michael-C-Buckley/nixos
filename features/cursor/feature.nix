{
  tags = [ "desktop" ];

  packages = { callPackage, ... }: {
    cursor = callPackage ./package.nix { };
  };

  config = {
    imports = [ ./nixos.nix ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
