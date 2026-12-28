{
  imports = [
    ./_boot.nix
    ./hardware/cachyos.nix
    ./hardware/system.nix
    ./hardware/nixos.nix
    ./filesystems/nixos.nix
    ./network/nixos.nix
    ./night-led/nixos.nix
  ];

  _module.args.debianStorage = import ./storage.nix;

  hjem.users.michael = {
    imports = [ ./hjem.nix ];
  };

  users.users.michael.uid = 1000;
}
