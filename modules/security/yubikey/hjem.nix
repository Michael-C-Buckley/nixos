{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  agent = config.services.ssh-agent;
  provider = "${pkgs.yubico-piv-tool}/lib/libykcs11.so";
in
{
  options.custom.yubikey.enable = lib.mkEnableOption "YubiKey tools";

  config = lib.mkIf config.custom.yubikey.enable (
    lib.mkMerge (
      [ { packages = import ./_packages.nix pkgs; } ]
      ++ lib.optional (options ? services.ssh-agent.pkcs11Whitelist) (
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
    )
  );
}
