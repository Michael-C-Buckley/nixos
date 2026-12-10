{
  pkgs,
  ...
}:
{
  environment.systemPackages = import ./_packages.nix pkgs;
}
