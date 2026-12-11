{
  imports = [
    ./_boot.nix
    ./hardware/system.nix
    ./hardware/nixos.nix
    ./network/nixos.nix
    ./night-led/nixos.nix
  ];

  custom.rex.users = [ "michael" ];

  hjem.users.michael = {
    imports = [ ./hjem.nix ];
  };

  services.greetd.settings.initial_session = {
    user = "michael";
    command = "start-hyprland";
  };

  users.users.michael.uid = 1000;
}
