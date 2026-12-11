{
  packages = { callPackage, ... }: {
    rex-attach = callPackage ./package-attach.nix { };
  };

  config = ./nixos.nix;
}
