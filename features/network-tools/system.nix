{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.network-tools.enable = lib.mkEnableOption "network diagnostic tools";

  config = lib.mkIf config.custom.network-tools.enable {
    environment.systemPackages = with pkgs; [
      # Web
      curl
      wget
      dig

      # Hardware
      ethtool
      tcpdump
      net-tools
      unixtools.arp
      unixtools.netstat
      iperf3

      # Layer 2
      bridge-utils
      cdpr
      lldpd
      vlan

      # Layer 3
      dhcpcd
      frr
      inetutils
      ndisc6

      # Security
      nmap
      wireguard-tools
    ];
  };
}
