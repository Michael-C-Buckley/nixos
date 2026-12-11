{
  tags = [ "desktop" ];

  config =
    {
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      environment.systemPackages = [
        pkgs.wavemon
      ];
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };

    };
}
