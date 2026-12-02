{
  imports = [
    # Templates
    ../presets/base.nix
    ../presets/metal.nix

    # Graphical
    ../graphical/tuigreet.nix
    ../graphical/cursor-gtk-qt.nix
    ../graphical/hyprland.nix
    ../graphical/mime.nix
    ../graphical/oxwc.nix
    ../graphical/wayland-shell.nix

    # Packages
    ../packages/desktop.nix
    ../packages/dev.nix
    ../packages/network.nix
    ../packages/fonts.nix

    #Security
    ../security/tpm2.nix
    ../security/yubikey.nix

    # System
    ../system/wifi.nix

    # Virtualization
    ../virtualization/containerlab.nix
    ../virtualization/libvirt.nix
  ];

  hjem.users.michael.imports = [ ../../hjem/presets/nixos-desktop.nix ];
  programs.umbriel.enable = true;

  services.oo7.enable = true;

  systemd.network.wait-online.enable = false;
}
