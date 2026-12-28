{
  tags = [
    "base"
    "desktop"
  ];
  packages = { callPackage, ... }: {
    nvim = callPackage ./package.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
