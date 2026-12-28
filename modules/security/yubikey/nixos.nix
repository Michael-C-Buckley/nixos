let
  nixosModule =
    {
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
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
in
{
  tags = [ "desktop" ];

  inherit nixosModule;

  config.imports = [
    nixosModule
    ({ michaelHome, ... }: { hjem.users = michaelHome ./hjem.nix; })
  ];
}
