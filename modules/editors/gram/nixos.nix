{
  tags = [ "desktop" ];
  packages = { callPackage, ... }: {
    gram = callPackage ./package.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
