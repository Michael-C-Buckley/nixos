{
  tags = [ "metal" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    services.netbird.enable = true;
  };
}
