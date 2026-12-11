{
  tags = [ "server" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    networking.useNetworkd = true;
  };
}
