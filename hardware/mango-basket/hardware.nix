{
  config,
  lib,
  pkgs,
  modulesPath,
  age,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    ./containers
    ./podmen
    # ./prometheus.nix
  ];

  systemd.services.fluent-bit.serviceConfig = {
    User = "root";
    ProtectSystem = "none";
  };
  users.groups.systemd-journal.members = [ "fluent-bit" ];

  age = {
    identityPaths = [ "/home/loafey/.ssh/id_ed25519" ];
    secrets = {
      rss = {
        mode = "444";
        file = ./secrets/rss.age;
      };
      woof.file = ./secrets/woof.age;
      grafana.file = ./secrets/grafana.age;
      monero-mining.file = ./secrets/monero-mining.age;
    };
  };

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];
  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs.forceImportRoot = false;
  networking.hostId = "f08cba2b";
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.kernel.sysctl = {
    "net.ipv4.ip_unprivileged_port_start" = 80;
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/01dd624b-379c-41b4-b82d-397a14f59c0d";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/4FF8-6541";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  fileSystems."/mnt/fruit-bowl" = {
    device = "fruit-bowl";
    fsType = "zfs";
  };

  fileSystems."/mnt/fruit-bowl/services" = {
    device = "fruit-bowl/services";
    fsType = "zfs";
  };

  swapDevices = [ { device = "/dev/disk/by-uuid/8736ea29-652d-4564-a345-a1fd65162f9a"; } ];

  system.activationScripts.script.text = "chmod o+rw /dev/ttyACM0";

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking = {
    useDHCP = lib.mkDefault true;
    nat = {
      enable = true;
      internalInterfaces = [ "ve-+" ];
      # externalInterface = "eno1";
      # enableIPv6 = true;
    };
    nameservers = [
      "100.126.246.123"
    ];
  };

  # fileSystems."/tmp/net_cls" = {
  #   device = "net_cls";
  #   fsType = "cgroup";
  #   options = [ "net_cls" ];
  # };

  # networking.interfaces.eno1.useDHCP = lib.mkDefault true;
  # networking.interfaces.enp3s0.useDHCP = lib.mkDefault true;

  systemd.services.stormy = {
    enable = true;
    path = [ pkgs.nix ];
    after = [ "network.target" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      WorkingDirectory = "/home/loafey/Git/stormy";
      ExecStart = "${pkgs.nix}/bin/nix develop -c cargo run --release";
      User = "loafey";
      Group = "users";
    };
  };

  systemd.services.log-boot = {
    enable = true;
    path = [ pkgs.zsh ];
    after = [ "network.target" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      WorkingDirectory = "/home/loafey/Git";
      ExecStart = "${pkgs.zsh}/bin/zsh log-boot.sh";
      User = "loafey";
      Group = "users";
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
