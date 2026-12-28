{
  tags = [ "desktop" ];
  config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      hjem.extraModules = [
        ./hjem.nix
        { packages = lib.optional config.hardware.bluetooth.enable pkgs.bluetui; }
      ];
    };
}
