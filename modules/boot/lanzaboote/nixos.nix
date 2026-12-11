{
  config =
    {
      config,
      inputs,
      lib,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;

      imports = [ inputs.lanzaboote.nixosModules.default ];

      config = lib.mkIf config.boot.lanzaboote.enable {
        boot = {
          loader = {
            systemd-boot.enable = false;
            limine.enable = lib.mkForce false;
          };
          lanzaboote = {
            pkiBundle = "/var/lib/sbctl";
            configurationLimit = 10;
          };
        };
      };
    };
}
