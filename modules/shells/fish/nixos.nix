{
  packages = { callPackage, ... }: {
    fish = callPackage ./package.nix { };
  };

  config =
    args@{ lib, michaelHome, ... }:
    {
      hjem.users = lib.mkIf (lib.elem "fish" (args.tags or [ ])) (michaelHome ./hjem.nix);
      programs.fish.enable = true;
    };
}
