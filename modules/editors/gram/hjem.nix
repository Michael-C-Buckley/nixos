{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.gram.enable = lib.mkEnableOption "the Gram editor";

  config = lib.mkIf config.custom.gram.enable {
    packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.localGram ];
    xdg.config.files."gram/themes/oasis_midnight_dark.json".source =
      ./config/themes/oasis_midnight_dark.json;
    activation.commands."30-gram-settings" = ''
      target=${lib.escapeShellArg "${config.xdg.config.directory}/gram/settings.jsonc"}
      if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        ${pkgs.coreutils}/bin/install -Dm600 ${./config/settings.jsonc} "$target"
      fi
    '';
  };
}
