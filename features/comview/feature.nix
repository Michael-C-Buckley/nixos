{
  packages = { callPackage, ... }: {
    comview = callPackage ./package.nix { };
  };
}
