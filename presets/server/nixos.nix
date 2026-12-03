{ pkgs, ... }:
{
  imports = [
    ../metal/nixos.nix
    ../../features/sops/nixos.nix
    ../../features/network-tools/system.nix
  ];

  environment.systemPackages = [ pkgs.cage ];
  networking.useNetworkd = true;
}
