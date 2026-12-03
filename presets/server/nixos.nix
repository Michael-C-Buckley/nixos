{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.server.enable = lib.mkEnableOption "the bare metal server preset";

  config = lib.mkIf config.custom.presets.server.enable {
    custom = {
      presets.metal.enable = lib.mkDefault true;
      sops.enable = lib.mkDefault true;
      network-tools.enable = lib.mkDefault true;
    };

    environment.systemPackages = [ pkgs.cage ];
    networking.useNetworkd = true;
  };
}
