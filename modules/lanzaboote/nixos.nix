{
  config =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.boot.lanzaboote.latestEntry;
      latest = import ./_latest-entry.nix {
        inherit lib pkgs;
        namespace = "nixos";
        title = "NixOS";
      };
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ inputs.lanzaboote.nixosModules.default ];

      options.boot.lanzaboote.latestEntry = latest.options;

      config = lib.mkIf config.boot.lanzaboote.enable (
        lib.mkMerge [
          {
            boot = {
              loader = {
                systemd-boot.enable = false;
                limine.enable = lib.mkForce false;
              };
              lanzaboote = {
                pkiBundle = "/var/lib/sbctl";
                configurationLimit = 3;
                # Group NixOS generations under their distro name.
                sortKey = latest.generationSortKey cfg;
              };
            };
          }

          # Upstream keeps its lzbt hook private, so wrap the installer that
          # switch-to-configuration calls instead of the hook option itself.
          (lib.mkIf cfg.enable {
            system.build.installBootLoader = lib.mkForce (
              pkgs.writeShellScript "install-lanzaboote-latest" ''
                set -euo pipefail
                ${config.boot.loader.external.installHook} "$@"
                ${latest.command cfg config.boot.loader.efi.efiSysMountPoint}
              ''
            );
          })
        ]
      );
    };
}
