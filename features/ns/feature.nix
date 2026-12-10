{
  packages = { callPackage, ... }: {
    ns = callPackage ./package.nix { };
  };
}
