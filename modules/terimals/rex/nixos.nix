{
  packages = { callPackage, ... }: {
    rex-attach = callPackage ./package-attach.nix { };
  };

  config =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.custom.rex;
      rex = config.services.rex.package;
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ inputs.rex.nixosModules.default ];

      options.custom.rex.users = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Hjem users that run a personal Rex server.";
      };

      config = lib.mkIf (cfg.users != [ ]) {
        environment.systemPackages = [ pkgs.localRexAttach ];

        hjem.users = lib.genAttrs cfg.users (_: {
          packages = [ rex ];

          systemd.services.rex = {
            description = "Rex Server";
            wantedBy = [ "default.target" ];
            # Programs launched by Rex need the user session's PATH.
            enableDefaultPath = false;
            environment = {
              GODEBUG = "";
              REX_CGROUP_DELEGATED = "1";
              TERMINFO_DIRS = "${rex}/share/terminfo:";
            };
            serviceConfig = {
              ExecStart = "${lib.getExe rex} server run";
              Type = "notify";
              NotifyAccess = "main";
              Restart = "on-failure";
              RestartSec = "5s";
              KillMode = "mixed";
              OOMPolicy = "continue";
              OOMScoreAdjust = 0;
              Delegate = true;
              DelegateSubgroup = "server";
            };
          };
        });
      };
    };
}
