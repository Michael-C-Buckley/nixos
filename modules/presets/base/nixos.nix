{
  tags = [ "base" ];
  config =
    {
      inputs,
      pkgs,
      lib,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [
        inputs.nixos-core.nixosModules.default
        ./system.nix
        ({ michaelHome, ... }: { hjem.users = michaelHome ./hjem.nix; })
      ];

      boot.initrd.systemd = {
        emergencyAccess = "$y$j9T$nLo0vU4Q0O5n0Co3nWLsB1$/3nIIizcrSTcnkw.28CTn6pvuhaoMmJNVMUW4Ulx0g5";
        packages = [ pkgs.busybox ];
      };

      time = {
        timeZone = "America/New_York";
        hardwareClockInLocalTime = false;
      };

      # Python's docs are currently failing at time of writing
      documentation.doc.enable = false;

      system.nixos-core.enable = true;

      services.openssh.enable = lib.mkDefault true;
    };
}
