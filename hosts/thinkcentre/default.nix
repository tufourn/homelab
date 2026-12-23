{
  inputs,
  config,
  modulesPath,
  pkgs,
  ...
}: {
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    inputs.disko.nixosModules.disko
    inputs.nixos-facter-modules.nixosModules.facter
    ./disko.nix
    ./disko-incus.nix
  ];

  facter.reportPath = ./facter.json;

  virtualisation.incus = {
    enable = true;
    preseed = {
      storage_pools = [
        {
          name = "default";
          driver = "zfs";
          config = {
            source = "tank/incus";
            "zfs.pool_name" = "tank/incus";
          };
        }
      ];

      profiles = [
        {
          name = "default";
          devices = {
            root = {
              type = "disk";
              path = "/";
              pool = "default";
            };

            eth0 = {
              type = "nic";
              nictype = "bridged";
              parent = "br10g";
              name = "eth0";
            };
          };
        }
      ];
    };
  };

  services.tailscale.enable = true;

  networking = {
    hostName = "thinkcentre";
    hostId = "b29c4e4e";
    useDHCP = false;

    nftables = {
      enable = true;
      flushRuleset = false;
    };

    bridges.br10g.interfaces = ["enp1s0f0"];

    interfaces = {
      eno1.useDHCP = true;
      enp1s0f0.useDHCP = false;
      enp1s0f1.useDHCP = false;
      br10g.useDHCP = false;
    };

    firewall = {
      enable = true;
      trustedInterfaces = [
        config.services.tailscale.interfaceName
      ];
      allowedUDPPorts = [config.services.tailscale.port];
    };
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  boot = {
    supportedFilesystems = ["zfs"];

    zfs = {
      extraPools = ["tank"];
      devNodes = "/dev/disk/by-id";
    };

    initrd.systemd.network.wait-online.enable = false;

    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        efiInstallAsRemovable = true;
      };

      efi.canTouchEfiVariables = false;
    };
  };

  systemd.network.wait-online.enable = false;

  systemd.services.incus = {
    after = ["zfs-import-tank.service"];
    requires = ["zfs-import-tank.service"];
  };

  services.zfs.autoScrub.enable = true;

  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMA6cOq8mrhuV0gHWtSdlMEBa+4yHevLqC677fSz5lxb"
  ];

  users.users.tufourn = {
    isNormalUser = true;
    uid = 1000;
    shell = pkgs.bashInteractive;
    extraGroups = ["wheel" "incus-admin"];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMA6cOq8mrhuV0gHWtSdlMEBa+4yHevLqC677fSz5lxb"
    ];
  };

  environment.systemPackages = with pkgs; [
    curl
    gitMinimal
    vim
    herdr
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "24.05";
}
