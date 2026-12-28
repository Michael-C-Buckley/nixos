{
  tags = [ "desktop" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    imports = [
      ./system.nix
      ({ hjemModules, michaelHome, ... }: {
        hjem.users = michaelHome hjemModules.desktop-managed;
      })
    ];

    systemd.network.wait-online.enable = false;
  };
}
