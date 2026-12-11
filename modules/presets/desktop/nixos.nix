{
  tags = [ "desktop" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    imports = [ ./system.nix ];

    systemd.network.wait-online.enable = false;
  };
}
