{
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    inputs.nixos-core.nixosModules.default
    ./system.nix
    ../../features/hjem/nixos.nix
    ../../users/michael/nixos.nix
    ../../users/shawn/nixos.nix
    ../../features/nix/nixos.nix
    ../../features/openssh/nixos.nix
    ../../features/sudo/nixos.nix
    ../../features/direnv/nixos.nix
    ../../features/zsh/nixos.nix
  ];

  boot.initrd.systemd = {
    emergencyAccess = "$y$j9T$nLo0vU4Q0O5n0Co3nWLsB1$/3nIIizcrSTcnkw.28CTn6pvuhaoMmJNVMUW4Ulx0g5";
    packages = [ pkgs.busybox ];
  };
  networking.nftables.enable = lib.mkDefault true;
  services = {
    bootvine.enable = true;
    gnome.gcr-ssh-agent.enable = false;
    chrony.enable = true;
    timesyncd.enable = false;
  };

  time = {
    timeZone = "America/New_York";
    hardwareClockInLocalTime = false;
  };

  system.nixos-core.enable = true;
}
