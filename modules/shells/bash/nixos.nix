{
  tags = [
    "base"
    "bash"
  ];

  packages = { callPackage, ... }: {
    bash = callPackage ./package.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
