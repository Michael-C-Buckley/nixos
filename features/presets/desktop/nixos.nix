{
  imports = [ ./system.nix ];

  systemd.network.wait-online.enable = false;
}
