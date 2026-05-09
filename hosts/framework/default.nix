{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  user-helpers,
  userConfig,
  ...
}: let
  system = "x86_64-linux";
  legacySysPkgs = nixpkgs.legacyPackages.${system};
  lib = nixpkgs.lib;
  shared = import ../shared {inherit inputs nixpkgs nixpkgs-unstable;};
in {
  imports = [
    # ./fs.nix # migrate to disko if reformatting at some point
    ./hardware-configuration.nix
    inputs.lowrisc-it.nixosModules.lowrisc
    shared
  ];

  virtualisation.docker.enable = true;

  environment.sessionVariables = {
    DOCKER_HOST = "unix:///run/user/1000/docker.sock";
  };

  networking = {
    hostName = userConfig.hostname; # Define your hostname.
    networkmanager.enable = true;
    networkmanager.dns = "none";
    dhcpcd.extraConfig = "nohook resolv.conf";
    nameservers = [
      "1.1.1.1"
      "8.8.4.4"
      "8.8.8.8"
    ];
    search = [ "servers.lowrisc.org" ];
    firewall.enable = true;
    useDHCP = lib.mkDefault true;
    enableIPv6 = true;
    hosts = {
      # "127.0.0.1"   = [ "dashboards.lowrisc.org" "notes.lowrisc.org" ];
      # "10.110.65.4" = [ "notes-test.lowrisc.org" "notes.lowrisc.org" ];
    };
  };


  services.telegraf = {
    enable = true;
    extraConfig = {
      agent.interval = "10s";
      outputs.postgresql = [{
        connection = "host=localhost port=5432 user=telegraf password=5I69dzqpjYy4MBXhQtg7Z4g3ZOX03bNY dbname=telegraf sslmode=disable";
      }];
      inputs.cpu = [{ percpu = false; totalcpu = true; }];
    };
  };

  # For Longhorn k8s
  services.openiscsi = {
    enable = true;
    name = "${userConfig.hostname}-initiatorhost";
  };

  systemd.services.iscsid.serviceConfig = {
    PrivateMounts = "yes";
    BindPaths = "/run/current-system/sw/bin:/bin";
  };

  users.users.${userConfig.username} = user-helpers.mkUserCfg {
    inherit nixpkgs;
    name = userConfig.username;
  };

  home-manager = user-helpers.mkHomeManager {
    inherit inputs;
    users = [userConfig.username];
  };

  # lowrisc specific
  lowrisc = {
    identity = userConfig.email;
    auth.gcloudCli.enable = true;
    configSync.enable = true;
    nebula.enable = true;
    tools = {
      enable = true;
      admin.enable = true;
    };
    applyUdevRules = true;
    faillock.enable = true;
    itPolicy.workstation = true;
    kubeAuthPlugin.enable = true;
    network = true;
    nixRegistry.enable = true;
    usePublicCache = true;
  };

  security.pam.u2f = {
    enable = true;
    settings = {
      origin = "pam://localhost";
      cue = true;
      pinverification = 0;
      authfile = legacySysPkgs.writeText "u2f_keys" ''
tyeb:qrsNQgr9raQrq9QyG4/XK3tUZA4I0r6DuSzXsuckjqO4cwxh+8FaHMcQSlbWg/VyiCIOYIQy/gfpjoYvrWOPCw==,6tWDrHqDLZP84AbjKAahp+4Tqr/GV+2axupswJDR8FPdl6EwU8fnzT7jvc9SVWTJ9mZNSLr/PhHl1C9U3FzFQw==,es256,+presence
'';
    };
  };

  services.rke2 = {
    enable = true;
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

  programs.ssh.extraConfig = ''
    Host github
      HostName github.com
      User git
      IdentityFile /home/${userConfig.username}/.ssh/id_ed25519
      IdentitiesOnly yes

    Host github-personal
      HostName github.com
      User git
      IdentityFile /home/${userConfig.username}/.ssh/personal_git
  '';

  # Install firefox.
  programs.firefox.enable = true;
  programs.fish.enable = true;
  programs.niri.enable = true;

  security.pam.services.sudo.u2fAuth = true;
  security.pam.services.sudo.unixAuth = false;
  security.pam.services.polkit-1.u2fAuth = true;
  security.pam.services.polkit-1.unixAuth = false;

  nixpkgs.config.allowUnfree = true; # needed for 1password
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [userConfig.username];
  };
}
