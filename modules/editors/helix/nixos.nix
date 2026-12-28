{
  tags = [ "desktop" ];
  packages = { callPackage, ... }: {
    helix = callPackage ./package.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
