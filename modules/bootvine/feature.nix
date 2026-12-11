{
  tags = [ "base" ];
  config = { lib, ... }: {
    services.bootvine.enable = lib.mkDefault true;
  };
}
