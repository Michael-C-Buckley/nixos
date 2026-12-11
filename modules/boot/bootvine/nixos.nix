{
  tags = [ "base" ];
  config = { lib, ... }: {
    _file = __curPos.file;
    key = __curPos.file;
    services.bootvine.enable = lib.mkDefault true;
  };
}
