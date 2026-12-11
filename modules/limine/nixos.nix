{
  config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.boot.loader.limine;
      sb = cfg.secureBoot.enable;
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkIf cfg.enable {
        environment.systemPackages = lib.optionals sb [
          pkgs.sbctl
          pkgs.efibootmgr
        ];
        boot.loader = {
          efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
          };
          systemd-boot.enable = false;
          grub.enable = false;

          limine = {
            efiSupport = true;
            biosSupport = false;
            maxGenerations = 15;
            enrollConfig = sb;
            validateChecksums = sb;
            panicOnChecksumMismatch = sb;
            enableEditor = !sb;
          };
        };
      };
    };
}
