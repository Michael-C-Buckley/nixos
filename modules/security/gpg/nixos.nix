let
  nixosModule =
    { config, lib, ... }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config =
        lib.mkIf (config.programs.gnupg.agent.enable && config.programs.yubikey-touch-detector.enable)
          {
            environment.etc."gnupg/scdaemon.conf".source = ./scdaemon.conf;

            hardware.gpgSmartcards.enable = true;

            services.pcscd.enable = true;

            # https://github.com/NixOS/nixpkgs/issues/290926
            security.polkit.extraConfig = ''
              polkit.addRule(function(action, subject) {
                if ((action.id == "org.debian.pcsc-lite.access_pcsc" ||
                     action.id == "org.debian.pcsc-lite.access_card") &&
                    subject.user == "michael") {
                  return polkit.Result.YES;
                }
              });
            '';
          };
    };
in
{
  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
