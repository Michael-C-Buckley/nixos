{
  packages = { callPackage, ... }: {
    openpgp-card-ssh-agent = callPackage ./package.nix { };
  };
}
