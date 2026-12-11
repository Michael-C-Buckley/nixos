{
  tags = [ "desktop" ];

  config = {
    imports = [ ./nixos.nix ];
    hjem.extraModules = [
      ./hjem.nix
      ./yubikey-linux/hjem.nix
    ];
  };
}
