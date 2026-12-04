{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./system.nix ];

  config = lib.mkIf config.custom.presets.desktop.enable {
    custom = {
      # Templates
      presets = {
        metal.enable = on;
        dev.enable = on;
      };

      # Graphical
      cursor.enable = on; # Mouse cursor, not the editor
      mime.enable = on;
      oxwc.enable = on;
      mango.enable = on;

      # Packages
      network-tools.enable = on;
      fonts.enable = on;

      # Security
      yubikey.enable = on;

      # System
      wifi.enable = on;

      # Virtualization
      containerlab.enable = on;
    };

    programs = {
      hyprland.enable = on;
      noctalia.enable = on;
      umbriel.enable = on;
    };

    services = {
      greetd.enable = on;
      ssh-host-tpm-agent.enable = on;
      oo7.enable = true;
    };

    security.tpm2.enable = on;
    virtualisation.libvirtd.enable = on;

    systemd.network.wait-online.enable = false;
  };
}
