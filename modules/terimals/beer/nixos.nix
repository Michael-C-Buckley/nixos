{
  packages = { callPackage, ... }: {
    beer = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
