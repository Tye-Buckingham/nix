{
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}: {
  imports = [
    # ./fs.nix # migrate to disko if reformatting at some point
    ./hardware-configuration.nix

    inputs.lowrisc-it.nixosModules.lowrisc
  ];

  lowrisc = {
    identity = "tye.buckingham@lowrisc.org";
    auth.gcloudCli.enable = true;
    configSync.enable = true;
    nebula.enable = true;
    tools = {
      enable = true;
      admin.enable = true;
    };
    applyUdevRules = true;
    faillock.enable = true;
    itPolicy.workstation = false; # should be true
    kubeAuthPlugin.enable = true;
    network = true;
    nixRegistry.enable = true;
    usePublicCache = true;
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/London";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the Cinnamon Desktop Environment.
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "uk";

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

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  users.users.tyeb = {
    isNormalUser = true;
    description = "Tye Buckingham";
    extraGroups = ["networkmanager" "wheel"];
    packages = with pkgs; [
      #  thunderbird
      git
      emacs
      tree
    ];
    shell = pkgs.fish;
  };

  # Install firefox.
  programs.firefox.enable = true;

  programs.fish.enable = true;

  home-manager = let
    system = "x86_64-linux";
    pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
  in {
    extraSpecialArgs = {inherit inputs pkgs-unstable;};
    useUserPackages = true;
    useGlobalPkgs = true;
    users = {tyeb = import ../../home-manager/default.nix;};
  };

  services.printing.drivers = [pkgs.hplip];

  services.clamav = {
    daemon.enable = true;
    updater.enable = true;
    clamonacc.enable = true;

    daemon.settings = {
      DetectPUA = true;
      OnAccessPrevention = true;
      OnAccessExtraScanning = true;
      OnAccessIncludePath = "/home/tyeb/Downloads";
    };
  };

  system.autoUpgrade = {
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

  nixpkgs.config.allowUnfree = true;
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = ["tyeb"];
  };

  environment.systemPackages =
    (with pkgs; [
      pam_u2f
      yubikey-manager
      age-plugin-yubikey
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

  system.stateVersion = "25.11";
}
