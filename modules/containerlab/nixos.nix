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
      environment.systemPackages = with pkgs; [
        containerlab
      ];

      virtualisation.docker.enable = true;

    };
}
