{
  packages = { pkgs, ... }: {
    cursor = pkgs.callPackage ./package.nix { };
  };

  config = {
    imports = [ ./nixos.nix ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
