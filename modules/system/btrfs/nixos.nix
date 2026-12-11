{
  config =
    # Applies whenever a file system uses Btrfs
    # TODO: Add bees
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkIf (config.boot.supportedFilesystems.btrfs or false) {
        boot = {
          # This sits between normal and default
          kernelPackages = lib.mkOverride 900 pkgs.linuxPackages_latest;
        };

        environment.systemPackages = with pkgs; [
          compsize
          duperemove
        ];

        services.btrfs.autoScrub.enable = true;
      };
    };
}
