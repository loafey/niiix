{ config, ... }: {
  autoStart = true;
  privateNetwork = true;
  hostAddress = "192.168.100.83";
  localAddress = "192.168.100.84";
  hostAddress6 = "fc00::de32";
  localAddress6 = "fc00::de33";

  config =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      programs.tcpdump.enable = true;

      services = {
        technitium-dns-server.enable = true;

        tailscale = {
          enable = true;
          interfaceName = "userspace-networking";
        };
      };
      networking = {
        firewall.enable = false;
        useHostResolvConf = lib.mkForce false;
      };

      services.resolved.enable = true;
      system.stateVersion = "24.11";
    };
}
