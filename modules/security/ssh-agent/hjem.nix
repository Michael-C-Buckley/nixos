{
  pkgs,
  lib,
  ...
}:

let
  pkg = pkgs.localOpenpgpCardSshAgent;
  socket = "openpgp.sock";
in
{
  _file = __curPos.file;
  key = __curPos.file;

  options.services.ssh-agent = {
    enable = lib.mkEnableOption { };
  };
  config = {
    packages = [ pkg ];

    environment.sessionVariables.SSH_AUTH_SOCK = lib.mkDefault "\${XDG_RUNTIME_DIR}/${socket}";

    systemd.services.ssh-agent = {
      description = "SSH authentication agent";
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${lib.getExe pkg} -H unix://%t/${socket}";
        ExecStartPre = "${pkgs.coreutils}/bin/install -d -m 0700 %h/.ssh %h/.ssh/active %t/${builtins.dirOf socket}";
        Environment = [ "SSH_AUTH_SOCK=%t/${socket}" ];
        Restart = "on-failure";
        RestartSec = 2;
        UMask = "0077";
        SuccessExitStatus = 2;
      };
    };
  };
}
