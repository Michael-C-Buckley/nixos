{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./system.nix ];

  config = lib.mkIf config.custom.presets.desktop.enable {
    custom = {
      presets = {
        metal.enable = on;
        # The base preset leaves these out on Finix
        base.packages.enable = on;
        dev.enable = on;
      };
      qt.enable = on;
      tpm2.enable = on;
      yubikey.enable = on;
      containerlab.enable = on;
      fonts.enable = on;
      network-tools.enable = on;
    };

    programs.hyprland.enable = on;
    services.ssh-host-tpm-agent.enable = on;

    fonts.fontconfig.enable = true;
  };
}
