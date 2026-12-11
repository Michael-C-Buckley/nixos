{
  tags = [ "base" ];

  config =
    { lib, ... }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      security = {
        sudo = {
          enable = true;
          extraConfig = "Defaults lecture=never";
        };
        pam = {
          rssh = {
            enable = true;
            settings.cue = lib.mkDefault true;
          };
          services.sudo.rssh = true;
        };
      };

    };
}
