{
  tags = [
    "base"
    "zsh"
  ];
  config = { michaelHome, ... }: {
    hjem.users = michaelHome ./hjem.nix;
  };
}
