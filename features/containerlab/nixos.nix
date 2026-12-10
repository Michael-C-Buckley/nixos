{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    containerlab
  ];

  virtualisation.docker.enable = true;

}
