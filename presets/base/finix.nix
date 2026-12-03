{
  config,
  lib,
  modules,
  pkgs,
  ...
}:
{
  imports = [
    ./system.nix
    modules.bash
    modules.getty
    modules.nix-daemon
    modules.sudo
    modules.sysklogd
  ];

  options.custom.presets.base.enable = lib.mkEnableOption "the base preset for every Finix host";

  config = lib.mkIf config.custom.presets.base.enable {
    # Unlike NixOS, this leaves custom.presets.base.packages off
    custom.filesystems.enable = lib.mkDefault true;

    time.timeZone = "America/New_York";

    programs = {
      bash.enable = true;
      sudo.enable = true;
    };

    services = {
      getty.enable = true;
      sysklogd.enable = true;
      nix-daemon = {
        enable = true;
        package = lib.mkDefault pkgs.nixVersions.latest;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
            "pipe-operators"
          ];
          trusted-users = [ "@wheel" ];
        };
      };
    };

    finit.tasks.hjem-prepare.conditions = [ "service/nix-daemon/ready" ];
  };
}
