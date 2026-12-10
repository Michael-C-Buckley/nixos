{
  imports = [
    ./_boot.nix
    ./hardware/system.nix
    ./hardware/nixos.nix
    ./network/nixos.nix
    ./night-led/nixos.nix
  ];

  custom.presets.desktop.enable = true;
  custom.rex.users = [ "michael" ];

  hjem.users.michael = {
    imports = [ ./hjem.nix ];
    gnupg = {
      enable = true;
      agent = {
        enable = true;
        enableSSHSupport = true;
      };
    };

  };

  services.greetd.settings.initial_session = {
    user = "michael";
    command = "start-hyprland";
  };

  users.users.michael.uid = 1000;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
}
