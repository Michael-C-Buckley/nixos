{
  tags = [ "desktop" ];

  config = {
    programs = {
      dux-shell = {
        enable = true;
        systemd.enable = true;
      };
    };
  };
}
