let
  nixosModule =
    let
      socket = "/run/ssh-tpm-agent.sock";
    in
    args@{
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.ssh-host-tpm-agent;
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ (import ./_ssh-host-agent.nix "/etc/ssh") ];

      config = lib.mkMerge [
        (lib.mkIf (lib.elem "desktop" (args.tags or [ ])) {
          security.tpm2.enable = lib.mkDefault true;
          services.ssh-host-tpm-agent.enable = false;
        })

        (lib.mkIf config.security.tpm2.enable {
          environment.systemPackages = with pkgs; [
            ssh-tpm-agent
            tpm2-tools
            age-plugin-tpm
          ];

          security.tpm2 = {
            pkcs11.enable = true;
            tctiEnvironment.enable = true;
          };
        })

        (lib.mkIf cfg.enable {
          security.tpm2.enable = true;

          systemd = {
            sockets.ssh-host-tpm-agent = {
              description = "SSH TPM Agent Socket";

              wantedBy = [ "sockets.target" ];

              socketConfig = {
                ListenStream = socket;
                SocketMode = "0600";
                SocketUser = "root";
                SocketGroup = "root";
              };
            };

            services.ssh-host-tpm-agent = {
              description = "SSH TPM Host Key Agent";

              requires = [ "ssh-host-tpm-agent.socket" ];
              after = [ "ssh-host-tpm-agent.socket" ];

              serviceConfig = {
                Type = "simple";
                User = "root";

                ExecStart = ''
                  ${pkgs.ssh-tpm-agent}/bin/ssh-tpm-agent \
                    --key-dir ${cfg.keyDirectory} -l ${socket}
                '';

                Restart = "on-failure";
                RestartSec = 2;

                NoNewPrivileges = true;
                ProtectHome = true;
                ProtectSystem = "strict";
                PrivateTmp = true;
              };
            };
          };

          services.openssh = {
            enable = true;
            hostKeys = [ ];
            # Keep the existing host keys during migration.
            # NixOS will continue to generate these if necessary.
            extraConfig = ''
              HostKeyAgent ${socket}
              HostKey ${cfg.keyDirectory}/${cfg.keyName}.pub
            '';
          };
        })
      ];
    };
in
{
  inherit nixosModule;

  config =
    args@{ lib, michaelHome, ... }:
    {
      imports = [ nixosModule ];
      hjem.users = lib.mkIf (lib.elem "tpm2" (args.tags or [ ])) (michaelHome ./hjem.nix);
    };
}
