{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.wifi.enable = lib.mkEnableOption "wireless tools and Bluetooth";

  config = lib.mkIf config.custom.wifi.enable {
    environment.systemPackages = [
      pkgs.wavemon
    ];
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };
}
