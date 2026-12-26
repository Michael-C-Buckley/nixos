{ config, lib, ... }:
{
  home = {
    username = "michael";
    homeDirectory = lib.mkDefault "/home/${config.home.username}";
    stateVersion = lib.mkDefault "26.05";
  };

  programs.nh.homeFlake = lib.mkDefault "${config.home.homeDirectory}/.config/nixos";
}
