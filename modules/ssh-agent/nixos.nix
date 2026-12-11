{
  tags = [
    "base"
    "metal"
  ];

  config =
    args@{ config, lib, ... }:
    let
      tags = args.tags or [ ];
    in
    {
      hjem.extraModules = [ ./hjem.nix ];
      services.gnome.gcr-ssh-agent.enable = lib.mkIf (lib.elem "base" tags) false;
      programs.ssh.startAgent = lib.mkIf (lib.elem "metal" tags) (
        lib.mkDefault (!config.programs.gnupg.agent.enableSSHSupport)
      );
    };
}
