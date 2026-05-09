{
  pkgs,
  lib,
  userConfig,
  ...
}: let
  spec-kit = pkgs.callPackage ../../../packages/spec-kit.nix {};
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
  gcloud = pkgs.google-cloud-sdk.withExtraComponents [pkgs.google-cloud-sdk.components.gke-gcloud-auth-plugin];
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
    vale
    vale-ls
    nodePackages.bash-language-server
    basedpyright
    terraform-ls
    dockerfile-language-server
    yaml-language-server
    helm-ls
    emacs-lsp-booster
    graphviz
    ripgrep
    tex
    dia
    diffoscope
    fuzzel
    swaylock
    alacritty
    claude-code
    gcc
    kubectl
    kind
    jq
    yq
    spec-kit
    pandoc
    xxd
    gcloud
    direnv
    opentofu
    terraform-ls
    python3
    ruff
    alsa-utils
    pulseaudio
    # busybox
    terraform
    mupdf
    terraform-lsp
    k9s
    kubernetes-helm
    helm-ls
    dig
    nixd
    kubectl-cnpg
    google-chrome
    usbutils
    pv
    bat
    ghostty
    postgresql_16
  ];

  programs.tmux = {
    enable = true;
    mouse = true;
  };

  home.file.".emacs.d/init-cua.el".text = ''
    (cua-mode 1)
    (setq cua-enable-cua-keys t)
  '';

  home.file.".emacs.d/init-recentf.el".text = ''
    (recentf-mode 1)
    (helm-mode 1)
  '';

  home.file.".emacs.d/init-neotree.el".text = ''
    (setq neo-window-width 30)
  '';

  home.file = {
    ".tmux.conf".source = ../../../dot-files/tyeb/.tmux.conf;
  };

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

    # For claude
    # set -gx PATH $HOME/.local/bin $PATH
  '';

  programs.emacs = {
    enable = true;
    extraPackages = epkgs: let
      emacs-reader = epkgs.trivialBuild {
        pname = "emacs-reader";
        version = "unstable";
        src = pkgs.fetchgit {
          url = "https://codeberg.org/MonadicSheep/emacs-reader.git";
          rev = "9824fc91eb51bec0edb8c3634a74d73226d26525";
          hash = "sha256-84v8NzAjH0djD98RKElzy3dIkSSh1c3OyjrHXR8cQrY=";
        };
        nativeBuildInputs = [ pkgs.gcc pkgs.pkg-config ];
        buildInputs = [ pkgs.mupdf pkgs.freetype ];
        preBuild = ''
          make render-core.so
          install -D render-core.so $out/share/emacs/site-lisp/render-core.so
        '';
      };
    in with epkgs; [
      emacs-reader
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
      terraform-mode
      dockerfile-mode
      yaml-mode
      # kubernetes
      zig-mode
      # kubed
      kubel
      # kele
      helm-lsp
      lsp-jedi
      apheleia
      kkp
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
