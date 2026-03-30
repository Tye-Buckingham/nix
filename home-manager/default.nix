{pkgs, ...}: {
  imports = [

  ];

  home.stateVersion = "25.11"; # Please read the comment before changing.

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
  };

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

  programs.git = {
    enable = true;
    settings.user = {
      email = "tye.buckingham@lowrisc.org";
      name = "Tye Buckingham";
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
