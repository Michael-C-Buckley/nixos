# Template for defaults of bare metal systems
{ pkgs, lib, ... }: {
  imports = [
    ../base/nixos.nix
    ../../features/sops/nixos.nix
    ../../features/modprobed-db/nixos.nix
    ../../features/kmscon/nixos.nix
  ];

  environment.systemPackages = import ./_packages.nix pkgs;

  boot.loader = {
    timeout = 10;
    # Systemd unless lanzaboote or something else is used
    systemd-boot = {
      enable = lib.mkDefault true;
      configurationLimit = 10;
      netbootxyz.enable = true;
    };
    efi.canTouchEfiVariables = true;
  };

  services.netbird.enable = true;

  programs = {
    ssh.startAgent = true;
    nh.enable = true;
    tack = {
      enable = true;
      package = lib.mkDefault (pkgs.localTack or pkgs.tack);
      nixConfTokens = true;
    };
  };
}
