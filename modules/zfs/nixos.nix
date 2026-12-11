{
  config =
    # Applies whenever a file system uses ZFS
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkIf (config.boot.supportedFilesystems.zfs or false) {
        boot = {
          kernelPackages = pkgs.linuxPackages;
          kernelModules = [ "zfs" ];
          zfs.forceImportRoot = true;
        };

        services.zfs.autoScrub.enable = true;
      };
    };
}
