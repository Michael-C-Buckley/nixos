{
  imports = [
    # Templates
    ../base/nixos.nix
    ../metal/nixos.nix

    # Graphical
    ../../features/tuigreet/nixos.nix
    ../../features/cursor/nixos.nix
    ../../features/hyprland/nixos.nix
    ../../features/noctalia/nixos.nix
    ../../features/umbriel/nixos.nix
    ../../features/mime/nixos.nix
    ../../features/oxwc/nixos.nix
    ../../features/wayland-shell/nixos.nix

    # Packages
    ./system.nix
    ../dev/system.nix
    ../../features/network-tools/system.nix
    ../../features/fonts/system.nix

    # Security
    ../../features/tpm2/nixos.nix
    ../../features/yubikey/nixos.nix

    # System
    ../../features/wifi/nixos.nix

    # Virtualization
    ../../features/containerlab/nixos.nix
    ../../features/libvirt/nixos.nix
  ];

  hjem.users.michael.imports = [ ./hjem-managed.nix ];

  services.oo7.enable = true;

  systemd.network.wait-online.enable = false;
}
