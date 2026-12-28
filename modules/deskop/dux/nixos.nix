{
  tags = [ "desktop" ];

  config = {
    programs = {
      dux-shell = {
        enable = true;
        systemd.enable = true;
      };
      dux-files = {
        enable = true;
        systemd.enable = true;
        portal.enable = true;
      };
      dux-search.enable = true;
      dux-calendar.enable = true;
    };

    services = {
      upower.enable = true;
      power-profiles-daemon.enable = true;
    };
  };
}
