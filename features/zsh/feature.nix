{
  packages = { callPackage, ... }: {
    zsh = callPackage ./package.nix { };
  };

  config.hjem.extraModules = [ ./hjem.nix ];
}
