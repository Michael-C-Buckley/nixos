{
  imports = [
    ./hardware.nix
    ./network.nix
    ./filesystems.nix
  ];

  boot.loader.limine.enable = true;

  hjem.users.michael.imports = [ ./hjem.nix ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  users.users.michael.uid = 1000;
}
