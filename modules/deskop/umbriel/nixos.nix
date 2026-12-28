{
  # MASKED: using dux
  enabled = false;
  tags = [ "desktop" ];

  config =
    { lib, ... }:
    {
      programs = {
        umbriel.enable = lib.mkDefault true;
        noctalia = {
          enable = true;
          recommendedServices.enable = true;
          systemd = {
            enable = true;
            target = "umbriel-session.target";
          };
        };
      };
      hjem.extraModules = [ ./hjem.nix ];
    };
}
