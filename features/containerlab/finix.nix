{
  config,
  lib,
  modules,
  pkgs,
  ...
}:
{
  imports = [ modules.docker ];

  options.custom.containerlab.enable = lib.mkEnableOption "containerlab on Docker";

  config = lib.mkIf config.custom.containerlab.enable {
    environment.systemPackages = [ pkgs.containerlab ];

    users.groups.clab_admins = { };

    services.docker.enable = true;
  };
}
