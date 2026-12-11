{
  tags = [ "metal" ];
  config =
    # Template for defaults of bare metal systems
    {
      pkgs,
      lib,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      environment.systemPackages = import ./_packages.nix pkgs;

      # The linker is giving me consistent trouble with manifests not matching
      # despite specifically not touching anything
      hjem.linker = null;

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
    };
}
