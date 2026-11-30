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
  ];

  facter.reportPath = ./facter.json;

  virtualisation.incus.enable = true;

  services.tailscale.enable = true;

  networking = {
    hostName = "thinkcentre";
    useDHCP = true;
    nftables.enable = true;
    firewall = {
      enable = true;
      trustedInterfaces = [
        config.services.tailscale.interfaceName
        "incusbr0"
      ];
      allowedUDPPorts = [config.services.tailscale.port];
    };
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;

  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = true;
    };

    efi.canTouchEfiVariables = false;
  };

  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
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
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "24.05";
}
