{
  tags = [ "desktop" ];

  config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      home = config.hjem.users.michael;
      gtkSettings = {
        gtk-cursor-theme-name = home.environment.sessionVariables.XCURSOR_THEME or "Adwaita";
        gtk-cursor-theme-size = home.environment.sessionVariables.XCURSOR_SIZE or "24";
      };
      format = pkgs.formats.ini { };
    in
    {
      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael = {
          packages = [ pkgs.adw-gtk3 ];
          environment.sessionVariables.GTK2_RC_FILES = "${home.directory}/.gtkrc-2.0";
          files.".gtkrc-2.0".text = ''
            gtk-cursor-theme-name="${gtkSettings.gtk-cursor-theme-name}"
            gtk-cursor-theme-size=${gtkSettings.gtk-cursor-theme-size}
          '';
          xdg.config.files = lib.genAttrs [ "gtk-3.0/settings.ini" "gtk-4.0/settings.ini" ] (_: {
            source = format.generate "gtk-settings.ini" { Settings = gtkSettings; };
          });
        };
      };
    };
}
