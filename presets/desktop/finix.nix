{
  imports = [
    ../metal/finix.nix
    ../../features/hyprland/finix.nix
    ../../features/qt/finix.nix
    ../../features/tpm2/finix.nix
    ../../features/yubikey/finix.nix
    ../../features/btrfs/finix.nix
    ../../features/containerlab/finix.nix
    # The base preset leaves these out on Finix
    ../base/system.nix
    ./system.nix
    ../dev/system.nix
    ../../features/fonts/system.nix
    ../../features/network-tools/system.nix
  ];

  fonts.fontconfig.enable = true;
  hjem.users.michael.imports = [ ./hjem-managed.nix ];
}
