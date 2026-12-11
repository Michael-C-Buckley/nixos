{
  tags = [ "base" ];

  packages = { callPackage, ... }: {
    zsh = callPackage ./package.nix { };
  };

  config =
    { lib, ... }:
    {
      programs.zsh.enable = lib.mkDefault true;
      hjem.extraModules = [ ./hjem.nix ];
    };
}
