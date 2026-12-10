{
  packages = { callPackage, ... }: {
    helix = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
