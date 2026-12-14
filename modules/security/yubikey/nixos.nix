let
  nixosModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      environment.systemPackages = import ./_packages.nix pkgs;

      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael =
          { config, options, ... }:
          let
            agent = config.services.ssh-agent;
            provider = "${pkgs.yubico-piv-tool}/lib/libykcs11.so";
          in
          {
            config = lib.mkMerge (
              lib.optional (options ? services.ssh-agent.pkcs11Whitelist) (
                lib.mkIf agent.enable {
                  services.ssh-agent.pkcs11Whitelist = [ "${provider}*" ];
                  packages = [
                    (pkgs.writeShellApplication {
                      name = "ssh-add-yubikey";
                      runtimeInputs = [ agent.package ];
                      text = ''
                        export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/${agent.socket}"
                        ssh-add "$@" -s ${provider}
                        identities=$(ssh-add -L)
                        while read -r key_type key_data comment; do
                          case "$comment" in
                            "Public key for Retired Key "* | "Public key for PIV Attestation")
                              ssh-add -q -d - <<< "$key_type $key_data $comment"
                              ;;
                          esac
                        done <<< "$identities"
                      '';
                    })
                  ];
                  assertions = [
                    {
                      assertion = pkgs.stdenv.hostPlatform.isLinux;
                      message = "YubiKey Linux integration requires Linux.";
                    }
                  ];
                }
              )
            );
          };
      };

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

  config.imports = [ nixosModule ];
}
