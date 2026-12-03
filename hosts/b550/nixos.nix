{
  imports = [
    ./hardware.nix
    ./network.nix
  ];

  custom.presets.server.enable = true;
}
