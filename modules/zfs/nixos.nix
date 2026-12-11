# Applies whenever a file system uses ZFS
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (config.boot.supportedFilesystems.zfs or false) {
    boot = {
      kernelPackages = pkgs.linuxPackages;
      kernelModules = [ "zfs" ];
      zfs.forceImportRoot = true;
    };

    services.zfs.autoScrub.enable = true;
  };
}
