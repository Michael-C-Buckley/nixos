# Loads YubiKey PIV keys through the SSH agent, when both are enabled
{
  config,
  lib,
  pkgs,
  ...
}:
let
  agent = config.services.ssh-agent;
  provider = "${pkgs.yubico-piv-tool}/lib/libykcs11.so";
in
{
  config = lib.mkIf (config.custom.yubikey.enable && agent.enable) {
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
  };
}
