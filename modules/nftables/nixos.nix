{
  tags = [ "base" ];
  config = { lib, ... }: {
    _file = __curPos.file;
    key = __curPos.file;
    networking.nftables.enable = lib.mkDefault true;
  };
}
