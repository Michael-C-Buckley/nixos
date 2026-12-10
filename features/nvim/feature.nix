{
  packages = { callPackage, ... }: {
    nvim = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
