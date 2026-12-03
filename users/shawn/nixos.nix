{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.users.shawn.enable = lib.mkEnableOption "the shawn user";

  config = lib.mkIf config.custom.users.shawn.enable {
    users.users.shawn = {
      shell = pkgs.zsh;
      uid = 2001;
      extraGroups = [
        "wheel"
      ]
      ++ lib.optional config.virtualisation.libvirtd.enable "libvirtd"
      ++ lib.optional config.virtualisation.docker.enable "docker"
      ++ lib.optional config.custom.containerlab.enable "clab_admins"
      ++ lib.optional config.security.tpm2.enable "tss";
      isNormalUser = true;
      openssh.authorizedKeys.keys = [ ];
    };
  };
}
