{
  pkgs,
  userConfig,
  ...
}: let
  tex = pkgs.texlive.combine {
    inherit
      (pkgs.texlive)
      scheme-small
      dvisvgm
      dvipng
      latexmk
      ucs
      minted
      luatex
      wrapfig
      amsmath
      ulem
      hyperref
      capt-of
      ;
    #(setq org-latex-compiler "lualatex")
    #(setq org-preview-latex-default-process 'dvisvgm)
  };
in {
  home.username = userConfig.username;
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
    tree
    fish
    nix-tree
    nh
    tmux
    vale
    vale-ls
    graphviz
    ripgrep
    tex
    dia
    diffoscope
    fuzzel
    swaylock
    alacritty
  ];

  home.file.".emacs.d/init-cua.el".text = ''
    (cua-mode 1)
    (setq cua-enable-cua-keys t)
  '';

  home.file.".emacs.d/init-neotree.el".text = ''
    (setq neo-window-width 30)
  '';

  # Let fish play nicely with vterm
  programs.fish.shellInit = ''
    function vterm_printf
        if begin; [ -n "$TMUX" ]; and string match -q -r "screen|tmux" "$TERM"; end
            # tell tmux to pass the escape sequences through
            printf "\ePtmux;\e\e]%s\007\e\\" "$argv"
        else if string match -q -- "screen*" "$TERM"
            # GNU screen (screen, screen-256color, screen-256color-bce)
            printf "\eP\e]%s\007\e\\" "$argv"
        else
            printf "\e]%s\e\\" "$argv"
        end
    end
  '';

  programs.emacs = {
    enable = true;
    extraPackages = epkgs:
      with epkgs; [
        quelpa
        use-package
        quelpa-use-package
        # gas-mode
        magit
        company
        yasnippet
        toml-mode
        exec-path-from-shell
        fish-completion
        eshell-git-prompt
        # dap-mode
        # dap-cpptools
        persistent-soft
        lsp-mode
        lsp-ui
        lsp-pyright
        rustic
        vterm
        linum-relative
        linum-off
        dashboard
        git-gutter
        git-gutter-fringe
        projectile-codesearch
        codesearch
        helm-projectile
        shell-here
        shell-pop
        doxymacs
        hideshow-org
        bison-mode
        python-isort
        zenburn-theme
        kaolin-themes
        ripgrep
      ];
    extraConfig = builtins.readFile ../../../dot-files/${userConfig.username}/.emacs;
  };

  # Enter git details:
  programs.git = {
    enable = true;
    settings.user = {
      email = userConfig.email;
      name = userConfig.fullName;
    };
  };
}
