{ config, lib, ... }:
{
  # security.sudo is on by default, so it can't say whether a host wants these
  options.custom.sudo.enable = lib.mkEnableOption "sudo with SSH agent authentication";

  config = lib.mkIf config.custom.sudo.enable {
    security = {
      sudo = {
        enable = true;
        extraConfig = "Defaults lecture=never";
      };
      pam = {
        rssh = {
          enable = true;
          settings.cue = lib.mkDefault true;
        };
        services.sudo.rssh = true;
      };
    };
  };
}
