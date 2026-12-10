{
  tags = [ "base" ];
  config.services = {
    chrony.enable = true;
    timesyncd.enable = false;
  };
}
