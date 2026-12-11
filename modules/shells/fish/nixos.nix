{
  packages = { callPackage, ... }: {
    fish = callPackage ./package.nix { };
  };

  config = {
    hjem.extraModules = [ ./hjem.nix ];
    programs.fish.enable = true;
  };
}
