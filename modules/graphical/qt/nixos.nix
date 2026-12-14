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
      profile = home.environment.profileDirectory;
      format = pkgs.formats.ini { };
    in
    {
      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael = {
          packages = [
            pkgs.qt6Packages.qt6ct
            pkgs.libsForQt5.qt5ct
          ];
          environment.sessionVariables = {
            QT_QPA_PLATFORMTHEME = "qt5ct";
            QT_PLUGIN_PATH = "${profile}/${pkgs.qt5.qtbase.qtPluginPrefix}:${profile}/${pkgs.qt6.qtbase.qtPluginPrefix}";
            QML2_IMPORT_PATH = "${profile}/${pkgs.qt5.qtbase.qtQmlPrefix}:${profile}/${pkgs.qt6.qtbase.qtQmlPrefix}";
          };
          xdg.config.files = builtins.listToAttrs (
            map
              (
                name:
                lib.nameValuePair "${name}/${name}.conf" {
                  source = format.generate "${name}.conf" {
                    Appearance = {
                      style = "Fusion";
                      custom_palette = true;
                      color_scheme_path = "${home.xdg.config.directory}/${name}/colors/noctalia.conf";
                    };
                  };
                }
              )
              [
                "qt5ct"
                "qt6ct"
              ]
          );
        };
      };
    };
}
