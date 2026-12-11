{
  tags = [ "metal" ];
  config = {
    _file = __curPos.file;
    key = __curPos.file;
    programs.tack = {
      enable = true;
      nixConfTokens = true;
    };
  };
}
