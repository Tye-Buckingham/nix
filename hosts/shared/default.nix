{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  ...
}: let
  system = "x86_64-linux";
  pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
  pkgs = nixpkgs.legacyPackages.${system};
in {
  system.stateVersion = "25.11";

  boot.loader.grub.enable = false;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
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

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        # Shows battery charge of connected devices on supported
        # Bluetooth adapters. Defaults to 'false'.
        Experimental = true;
        # When enabled other devices can connect faster to us, however
        # the tradeoff is increased power consumption. Defaults to
        # 'false'.
        FastConnectable = true;
      };
      Policy = {
        # Enable all controllers when they are found. This includes
        # adapters present on start as well as adapters that are plugged
        # in later on. Defaults to 'true'.
        AutoEnable = true;
      };
    };
  };
  services.blueman.enable = true;

  services.printing.drivers = [pkgs.hplip];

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
    (with pkgs; [
      pam_u2f
      yubikey-manager
      age-plugin-yubikey
      xwayland-satellite
      waybar
    ])
    ++ (with pkgs-unstable; [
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
}
