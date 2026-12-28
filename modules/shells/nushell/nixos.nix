{
  tags = [ "base" ];
  packages = { callPackage, ... }: {
    nushell = callPackage ./package.nix { };
  };

  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
