# Nushell for a hjem home: the stock package, with the wrapper's autoload set
# linked into Nushell's per-user vendor autoload directory. Tools come from the
# home's profile instead of the wrapper's PATH.
{
  lib,
  pkgs,
  ...
}:
{
  # Wins bin/nu over plain nushell, such as the one nvim's tooling brings
  packages = [ (lib.hiPrio pkgs.localNushell) ];
  xdg.data.files."nushell/vendor/autoload".source = pkgs.localNushell.autoload;
}
