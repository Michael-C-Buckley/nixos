{
  config,
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    inputs.nixos-core.nixosModules.default
    ./system.nix
  ];

  options.custom.presets.base.enable = lib.mkEnableOption "the base preset for every NixOS host";

  config = lib.mkIf config.custom.presets.base.enable {
    custom = {
      presets.base.packages.enable = lib.mkDefault true;
      nix.enable = lib.mkDefault true;
      sudo.enable = lib.mkDefault true;
    };

    programs = {
      direnv.enable = lib.mkDefault true;
      zsh.enable = lib.mkDefault true;
    };

    boot.initrd.systemd = {
      emergencyAccess = "$y$j9T$nLo0vU4Q0O5n0Co3nWLsB1$/3nIIizcrSTcnkw.28CTn6pvuhaoMmJNVMUW4Ulx0g5";
      packages = [ pkgs.busybox ];
    };
    networking.nftables.enable = lib.mkDefault true;
    services = {
      openssh.enable = lib.mkDefault true;
      bootvine.enable = lib.mkDefault true;
      gnome.gcr-ssh-agent.enable = false;
      chrony.enable = true;
      timesyncd.enable = false;
    };

    time = {
      timeZone = "America/New_York";
      hardwareClockInLocalTime = false;
    };

    system.nixos-core.enable = true;
  };
}
