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
      environment.systemPackages = import ./_packages.nix pkgs;
    };
}
