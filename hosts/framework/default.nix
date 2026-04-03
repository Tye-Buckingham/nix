{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  user-helpers,
  ...
}: let
  shared = import ../shared {inherit inputs nixpkgs nixpkgs-unstable;};
  in {
  imports = [
    # ./fs.nix # migrate to disko if reformatting at some point
    ./hardware-configuration.nix
    inputs.lowrisc-it.nixosModules.lowrisc
    shared
  ];

  networking.hostName = "tyeb"; # Define your hostname.

  users.users.tyeb = user-helpers.mkUserCfg {
    inherit nixpkgs;
    name = "tyeb";
  };

  home-manager = user-helpers.mkHomeManager {
    inherit inputs;
    users = ["tyeb"];
  };

  networking.networkmanager.enable = true;

  # lowrisc specific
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

  # Enable the XFCE Desktop Environment.
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "uk";

  # Install firefox.
  programs.firefox.enable = true;

  programs.fish.enable = true;

  nixpkgs.config.allowUnfree = true; # needed for 1password
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = ["tyeb"];
  };

}
