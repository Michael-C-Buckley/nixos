{
  tags = [ "desktop" ];

  config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) optionals;
      gfx = config.hardware.graphics.enable;
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkMerge [
        { virtualisation.libvirtd.enable = lib.mkDefault true; }
        (lib.mkIf config.virtualisation.libvirtd.enable {
          environment.systemPackages =
            with pkgs;
            optionals gfx [
              virt-manager
              virt-viewer
              tigervnc
            ];

          virtualisation.libvirtd = {
            allowedBridges = lib.mkDefault (builtins.attrNames config.networking.bridges);
            parallelShutdown = 5;
            qemu = {
              package = pkgs.qemu_kvm;
              runAsRoot = true;
              swtpm.enable = true;
            };
          };
        })
      ];
    };
}
