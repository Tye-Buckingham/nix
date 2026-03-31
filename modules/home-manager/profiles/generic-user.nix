{
  config,
  pkgs,
  ...
}: {
  imports = [
  ];

  home.username = "generic-user";
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;

  # Set default editor:
  home.sessionVariables = {
    EDITOR = "emacs";
  };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    firefox
    git
    emacs
    tree
  ];

  # programs.emacs = {
  #   enable = true;
  #   extraPackages = epkgs: [
  #     epkgs.nix-mode
  #     epkgs.magit
  #   ];
  # };

  # Enter git details:
  programs.git = {
    enable = true;
    settings.user = {
      email = "tye.buckingham@lowrisc.org";
      name = "Tye Buckingham";
    };
  };

  # move into home-manager
  # users.users.tyeb = {
  #   isNormalUser = true;
  #   description = "Tye Buckingham";
  #   extraGroups = ["networkmanager" "wheel"];
  #   packages = with pkgs; [
  #     #  thunderbird
  #     git
  #     emacs
  #     tree
  #   ];
  #   shell = pkgs.fish;
  # };
}
