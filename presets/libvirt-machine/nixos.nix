{ config, lib, ... }:
{
  options.custom.presets.libvirt-machine.enable = lib.mkEnableOption "the preset for libvirt guests";

  config = lib.mkIf config.custom.presets.libvirt-machine.enable {
    custom = {
      presets.base.enable = lib.mkDefault true;
      sops.enable = lib.mkDefault true;
    };

    boot.kernelParams = [
      "console=tty0"
      "console=ttyS0,115200n8"
    ];

    # Skip the pretty for these as it can mess with the serial consoles
    services.bootvine.enable = false;
  };
}
