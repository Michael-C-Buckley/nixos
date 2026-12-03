{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.containerlab.enable = lib.mkEnableOption "containerlab on Docker";

  config = lib.mkIf config.custom.containerlab.enable {
    environment.systemPackages = with pkgs; [
      containerlab
    ];

    virtualisation.docker.enable = true;
  };
}
