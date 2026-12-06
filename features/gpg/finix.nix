{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.gpg.enable = lib.mkEnableOption "GnuPG and its per-user agent";

  config = lib.mkIf config.custom.gpg.enable {
    environment.systemPackages = [ pkgs.gnupg ];
    environment.etc = {
      "gnupg/gpg-agent.conf".text = ''
        pinentry-program ${lib.getExe pkgs.pinentry-curses}
      '';
      "gnupg/scdaemon.conf" = lib.mkIf config.custom.yubikey.enable {
        source = ./scdaemon.conf;
      };
    };
  };
}
