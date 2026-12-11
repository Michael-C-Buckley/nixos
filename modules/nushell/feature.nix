{
  packages = { callPackage, ... }: {
    nushell = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
