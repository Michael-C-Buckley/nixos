{
  tags = [ "desktop" ];

  config =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        openpgp-card-tools
        #sequoia-sq # Failing to build
        localOpenpgpCardSshAgent
      ];
    };
}
