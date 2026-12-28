{
  # MASKED: using Rio as default currently
  enabled = false;
  tags = [ "desktop" ];

  packages = { callPackage, ... }: {
    beer = callPackage ./package.nix { };
  };

  config =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      environment.systemPackages = [
        inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.beer
      ];

      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael.xdg.config.files."beer/beer.toml".source = ./config/beer.toml;
      };
    };
}
