{
  tags = [
    "base"
    "zsh"
  ];

  packages = { callPackage, ... }: {
    zsh = callPackage ./package.nix { };
  };

  config =
    args@{ lib, michaelHome, ... }:
    {
      programs.zsh.enable = lib.mkDefault true;
      hjem.users = lib.mkIf (lib.elem "zsh" (args.tags or [ ])) (michaelHome ./hjem.nix);
    };
}
