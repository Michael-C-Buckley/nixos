{
  tags = [ "desktop" ];
  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
