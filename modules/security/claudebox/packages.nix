{
  packages = { callPackage, ... }: {
    claudebox = callPackage ./package.nix { };
  };
}
