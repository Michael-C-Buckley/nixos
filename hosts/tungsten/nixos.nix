{
  imports = [
    ./hardware.nix
    ./filesystems.nix
    ./network.nix
  ];
  custom.presets.libvirt-machine.enable = true;
  system.stateVersion = "26.11";
}
