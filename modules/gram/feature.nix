{
  packages = { callPackage, ... }: {
    gram = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
