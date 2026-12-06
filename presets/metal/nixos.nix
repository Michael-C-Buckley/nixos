# Template for defaults of bare metal systems
{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.custom.presets.metal.enable = lib.mkEnableOption "defaults for bare metal NixOS hosts";

  config = lib.mkIf config.custom.presets.metal.enable {
    custom = {
      presets.base.enable = lib.mkDefault true;
      sops.enable = lib.mkDefault true;
      modprobed-db.enable = lib.mkDefault true;
    };
    services.kmscon.enable = lib.mkDefault true;

    environment.systemPackages = import ./_packages.nix pkgs;

    boot.loader = {
      timeout = 10;
      # Systemd unless lanzaboote or something else is used
      systemd-boot = {
        enable = lib.mkDefault true;
        configurationLimit = 10;
        netbootxyz.enable = true;
      };
      efi.canTouchEfiVariables = true;
    };

    services.netbird.enable = true;

    programs = {
      ssh.startAgent = lib.mkDefault (!config.programs.gnupg.agent.enableSSHSupport);
      nh.enable = true;
      tack = {
        enable = true;
        package = lib.mkDefault (pkgs.localTack or pkgs.tack);
        nixConfTokens = true;
      };
    };
  };
}
