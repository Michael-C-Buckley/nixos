{
  imports = [
    ../../presets/libvirt-machine/nixos.nix
    ./hardware.nix
    ./filesystems.nix
    ./network.nix
  ];
  system.stateVersion = "26.11";
}
