{
  tags = [ "desktop" ];

  config =
    { lib, ... }:
    {
      programs.umbriel.enable = lib.mkDefault true;
      hjem.extraModules = [ ./hjem.nix ];
    };
}
