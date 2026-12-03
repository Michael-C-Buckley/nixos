{ pkgs, ... }:
{
  imports = [
    ../base/finix.nix
    ../../features/netbird/finix.nix
  ];

  environment.systemPackages = import ./_packages.nix pkgs;

  services.netbird.enable = true;
}
