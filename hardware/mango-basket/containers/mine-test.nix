{ config, ... }: {
  autoStart = true;
  privateNetwork = true;
  hostAddress = "192.168.100.81";
  localAddress = "192.168.100.82";
  hostAddress6 = "fc00::ab45";
  localAddress6 = "fc00::ab46";

  bindMounts = {
    "${config.age.secrets.monero-mining.path}".isReadOnly = true;

    "/monero" = {
      hostPath = "/data/monero";
      isReadOnly = false;
    };
  };

  config =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      fileSystems."/run/p2pool-data" = {
        device = "tmpfs";
        fsType = "tmpfs";
        options = [
          "size=16M"
          "mode=0750"
          "uid=996"
          "gid=995"
          "nodev"
          "nosuid"
        ];
      };

      services = {
        monero = {
          enable = true;
          prune = true;

          priorityNodes = [
            "p2pmd.xmrvsbeast.com:18080"
            "nodes.hashvault.pro:18080"
          ];

          extraConfig = ''
            zmq-pub=tcp://0.0.0.0:18083
            out-peers=128
            in-peers=64
            enforce-dns-checkpointing=1
            enable-dns-blocklist=1
          '';

          dataDir = "/monero";
        };

        p2pool = {
          enable = true;
          walletAddress = "$WALLET_ADDRESS";
          environmentFile = "/run/agenix/monero-mining";
          sidechain = "mini";
          extraArgs = [
            " --subaddress $SUBADDRESS"
            " --light-mode"
            " --data-api /run/p2pool-data"
            " --stratum 0.0.0.0:3333"
            " --stratum-api"
          ];
        };

        nginx = {
          enable = true;
          user = "p2pool";
          group = "p2pool";

          virtualHosts."p2pool-api.local" = {
            listen = [
              {
                addr = "0.0.0.0";
                port = 8088;
              }
            ];
            locations."/".alias = "/run/p2pool-data/";
          };
        };

        tailscale = {
          enable = true;
          interfaceName = "userspace-networking";
        };
      };

      environment.systemPackages = with pkgs; [
        p2pool
      ];

      networking = {
        firewall.enable = false;
        useHostResolvConf = lib.mkForce false;
      };

      services.resolved.enable = true;
      system.stateVersion = "24.11";
    };
}
