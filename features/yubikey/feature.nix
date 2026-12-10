{
  tags = [ "desktop" ];

  config = {
    imports = [ ./nixos.nix ];
    hjem.extraModules = [
      ./hjem.nix
      ./hjem-linux.nix
    ];
  };
}
