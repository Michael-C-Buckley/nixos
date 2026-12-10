{
  tags = [ "base" ];

  config = {
    imports = [ ./nixos.nix ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
