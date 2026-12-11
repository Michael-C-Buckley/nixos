{
  tags = [ "base" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    services = {
      chrony.enable = true;
      timesyncd.enable = false;
    };
  };
}
