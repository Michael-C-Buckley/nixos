{
  packages = { callPackage, ... }: {
    openssh-p384-sk = callPackage ./package.nix { };
  };
}
