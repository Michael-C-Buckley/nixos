{
  imports = [
    ./_boot.nix
    ./hardware/cachyos.nix
    ./hardware/system.nix
    ./hardware/nixos.nix
    ./network/nixos.nix
    ./night-led/nixos.nix
  ];

  hjem.users.michael = {
    imports = [ ./hjem.nix ];
  };

  users.users.michael.uid = 1000;
}
