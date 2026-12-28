{
  tags = [ "base" ];
  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
