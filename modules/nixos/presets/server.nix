{ pkgs, ... }:
{
  imports = [
    ./metal.nix
    ../security/sops.nix
    ../packages/network.nix
  ];

  environment.systemPackages = [ pkgs.cage ];
  networking.useNetworkd = true;
}
