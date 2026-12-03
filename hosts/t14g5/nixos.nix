{ lib, ... }:
{
  imports = [
    ../../presets/desktop/nixos.nix
    ../../features/btrfs/nixos.nix
    ../../features/lanzaboote/nixos.nix
    ./_boot.nix
    ./hardware/system.nix
    ./hardware/nixos.nix
    ./network/nixos.nix
    ./night-led/nixos.nix
  ];

  hjem.users.michael.imports = [ ./hjem.nix ];

  services.greetd.settings.initial_session = {
    user = "michael";
    command = "start-hyprland";
  };

  users.users.michael.uid = 1000;

  nix.settings = {
    experimental-features = lib.mkAfter [ "read-only-local-store" ];
    # Trust only the other local installation's unsigned builds for now.
    extra-substituters = [
      "local?root=/var/lib/machines/finix&read-only=true&trusted=true&priority=10"
    ];
    always-allow-substitutes = true;
  };

  systemd.services.nix-daemon.unitConfig.RequiresMountsFor = [
    "/var/lib/machines/finix/nix"
  ];
}
