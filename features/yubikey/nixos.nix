{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.yubikey.enable = lib.mkEnableOption "YubiKey smart-card support";

  config = lib.mkIf config.custom.yubikey.enable {
    environment.systemPackages = import ./_packages.nix pkgs;

    services = {
      pcscd.enable = true;
      udev.packages = [ pkgs.yubikey-personalization ];
    };

    programs.yubikey-touch-detector = {
      enable = true;
      libnotify = true;
      unixSocket = true;
    };

    # https://github.com/NixOS/nixpkgs/issues/290926
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.debian.pcsc-lite.access_card") {
          return polkit.Result.YES;
        }
      });

      polkit.addRule(function(action, subject) {
        if (action.id == "org.debian.pcsc-lite.access_pcsc") {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
