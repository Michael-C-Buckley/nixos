# Nushell for a hjem home: the stock package, with the wrapper's autoload set
# linked into Nushell's per-user vendor autoload directory. Tools come from the
# home's profile instead of the wrapper's PATH.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.nushell.enable = lib.mkEnableOption "Nushell with my autoload set";

  config = lib.mkIf config.custom.nushell.enable {
    custom.starship.enable = lib.mkDefault true;

    # Wins bin/nu over plain nushell, such as the one nvim's tooling brings
    packages = [ (lib.hiPrio pkgs.localNushell) ];
    xdg.data.files."nushell/vendor/autoload".source = pkgs.localNushell.autoload;
  };
}
