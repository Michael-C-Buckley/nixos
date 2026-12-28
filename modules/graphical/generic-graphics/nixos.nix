{
  tags = [ "generic-graphics" ];
  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
