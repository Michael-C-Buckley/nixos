{
  imports = [
    ./hardware.nix
    ./network.nix
    ./filesystems.nix
  ];

  custom.presets.desktop.enable = true;
  custom.rex.users = [ "michael" ];
  boot.loader.limine.enable = true;

  hjem.users.michael.imports = [ ./hjem.nix ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  services.greetd.settings.initial_session = {
    user = "michael";
    command = "start-hyprland";
  };

  users.users.michael.uid = 1000;
}
