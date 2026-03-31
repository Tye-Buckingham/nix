{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  pkgs,
  ...
}: let
  lib = nixpkgs.lib;
  pkgs = nixpkgs;
  user-helpers = import ../modules/users {inherit lib pkgs;};
  machines = ["framework"];
in {
  # system config
  nixosConfigurations = {
    framework = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs nixpkgs-unstable user-helpers;};
      modules = [
        ./framework
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.default
      ];
    };
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  services.printing.drivers = [nixpkgs.hplip];

  services.clamav = {
    # upstream into lowrisc-it
    daemon.enable = true;
    updater.enable = true;
    clamonacc.enable = true;

    daemon.settings = {
      DetectPUA = true;
      OnAccessPrevention = true;
      OnAccessExtraScanning = true;
      OnAccessIncludePath = "~/Downloads"; # does this work?
    };
  };

  system.autoUpgrade = {
    # upstream into lowrisc-it
    enable = true;
    flake = inputs.self.outPath;
    flags = [
      "--update-input"
      "nixpkgs"
      "--commit-lock-file"
      "-L" # print build logs
    ];
    dates = "02:00";
    randomizedDelaySec = "45min";
  };

  environment.systemPackages =
    (with nixpkgs; [
      pam_u2f
      yubikey-manager
      age-plugin-yubikey
    ])
    ++ (with nixpkgs-unstable; [
      sops
    ]);

  services.pcscd.enable = true;

  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.network.wait-online.anyInterface = true;
  systemd.network.networks."50-enp0s" = {
    matchConfig.Name = "enp0s";
    # acquire a DHCP lease on link up
    networkConfig.DHCP = "yes";
    # this port is not always connected and not required to be online
    linkConfig.RequiredForOnline = "no";
  };

  system.stateVersion = "25.11";
}
