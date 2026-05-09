(setq gc-cons-threshold 100000000)
(setq read-process-output-max (* 1024 1024)) ;; 1mb
(setenv "LSP_USE_PLISTS" "true")
(setq warning-minimum-level :error)
(setq debug-on-error nil)

(setq package-list
      '(all-the-icons exec-path-from-shell toml-mode quelpa-use-package quelpa lsp-ui flymake-easy arduino-mode annotate org-arbeitszeit org-elp flycheck-grammarly grammarly bnf-mode docker-compose-mode lsp-mode rustic rust-auto-use ob-rust flycheck-rust cargo-mode cargo rust-mode ht isortify python-isort basic-c-compile kivy-mode highlight-doxygen python-mode flycheck-pycheckers deadgrep eglot-fsharp ob-fsharp fsharp-mode aggressive-indent nhexl-mode languagetool flycheck-languagetool hungry-delete tikz dashboard function-args hydra dumb-jump flycheck kaolin-themes solarized-theme theme-changer neotree ob-async babel latex-math-preview math-symbol-lists cdlatex latex-unicode-math-mode latex-extra mips-mode ggtags afternoon-theme org iedit anzu comment-dwim-2 ws-butler dtrt-indent yasnippet undo-tree volatile-highlights helm-gtags helm-projectile zygospore projectile company use-package helm which-key))


(require 'package)
					; list the repositories containing them
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
	("melpa-stable" . "https://stable.melpa.org/packages/")
	("melpa" . "https://melpa.org/packages/")
	("nongnu" . "https://elpa.nongnu.org/nongnu/")
	("org" . "http://orgmode.org/elpa/")))

					; activate all the packages (in particular autoloads)
(package-initialize)

					; fetch the list of packages available
(unless package-archive-contents
  (package-refresh-contents))

					; install the missing packages
(dolist (package package-list)
  (unless (package-installed-p package)
    (package-install package)))

(unless (version< emacs-version "27.0")
  (setq custom--inhibit-theme-enable nil))

(global-set-key (kbd "M-x") 'helm-M-x)
(setq debug-on-error t)
;;disable splash screen and startup message
(setq inhibit-startup-message t)
(setq initial-scratch-message nil)
;; kill-buffer-and-window (popups when in multi-window
(global-set-key (kbd "C-x x") 'kill-buffer-and-window)
(global-set-key (kbd "C-/") 'comment-dwim)

;; window resizing
(global-set-key (kbd "M-<left>")  'shrink-window-horizontally)
(global-set-key (kbd "M-<right>") 'enlarge-window-horizontally)
(global-set-key (kbd "M-<down>")  'shrink-window)
(global-set-key (kbd "M-<up>")    'enlarge-window)
(global-set-key (kbd "M-=")       'balance-windows)

;; recentf
(require 'helm-for-files)
(require 'helm-buffers)
(define-key helm-map (kbd "<tab>") 'helm-execute-persistent-action)
(define-key helm-map (kbd "C-z")   'helm-select-action)
(defun my-helm-find-or-mini ()
  "helm-mini + helm-find-files in one session."
  (interactive)
  (unless helm-source-buffers-list
    (setq helm-source-buffers-list
          (helm-make-source "Buffers" 'helm-source-buffers)))
  (unless helm-source-find-files
    (setq helm-source-find-files
          (helm-make-source "Find Files" 'helm-source-ffiles)))
  (helm :sources '(helm-source-buffers-list
                   helm-source-recentf
                   helm-source-find-files
                   helm-source-buffer-not-found)
        :buffer "*helm find*"
        :ff-transformer-show-only-basename nil
        :prompt "Find: "))
(global-set-key (kbd "C-x C-f") #'my-helm-find-or-mini)


;; (global-set-key (kbd "C-x C-f") #'helm-mini)
(setq recentf-max-saved-items 200)
(setq recentf-auto-cleanup 'never)

(require 'quelpa)
(require 'quelpa-use-package)

;; 80 line length rule
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(setq-default display-fill-column-indicator-column 88)

;; screenshot svg
(defun screenshot-svg ()
  "Save a screenshot of the current frame as an SVG image.
Saves to a temp file and puts the filename in the kill ring."
  (interactive)
  (let* ((filename (make-temp-file "Emacs" nil ".svg"))
         (data (x-export-frames nil 'svg)))
    (with-temp-file filename
      (insert data))
    (kill-new filename)
    (message filename)))

(global-set-key (kbd "C-c s") 'screenshot-svg)

;; peek hjson
(defun peek-hjson ()
  (interactive)
  (let* ((path (thing-at-point 'filename t))
         (clean (replace-regexp-in-string "{proj_root}/" "" path))
         (full (expand-file-name clean (projectile-project-root))))
    (display-buffer (find-file-noselect full))))
(global-set-key (kbd "C-c C-p") 'peek-hjson)

;; write file
(defun my/write-file ()
  (interactive)
  (unless buffer-file-name
    (user-error "Buffer is not visiting a file"))
  (let ((before-save-hook nil)
	(after-save-hook nil)
	(write-file-functions nil)
	(write-contents-functions nil))
    (basic-save-buffer)))
(global-set-key (kbd "C-x C-w") 'my/write-file)

;; shell
(use-package shell-here
  :ensure t)
(define-key (current-global-map) "\C-c!" 'shell-here)

(use-package shell-pop
  :ensure t)
(global-set-key (kbd "C-p") 'shell-pop)

;; claude
(use-package claude-code-ide
  :quelpa (claude-code-ide :fetcher github :repo "manzaltu/claude-code-ide.el")
  :bind ("C-c C-'" . claude-code-ide-menu)
  :config
  (claude-code-ide-emacs-tools-setup))

;; font-size
(set-face-attribute 'default nil :height 180)

;; projectile
(setq projectile-enable-caching 'persistent)
;; (setq projectile-cache-file (expand-file-name "projectile.cache" user-emacs-directory))
(setq projectile-indexing-method 'native)
(projectile-mode +1)
;; Recommended keymap prefix on Windows/Linux
(define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)
(setq projectile-auto-discover nil)

;; projectile speedbar
;; (use-package projectile-speedbar
;;   :ensure t)

;; code search projectile
(use-package projectile-codesearch
  :straight t
  :no-byte-compile t)
(setq make-backup-files nil)
;; DEBUG
(defun debug-lsp-ui-doc-faces ()
  "Print all faces used in lsp-ui-doc popup."
  (with-current-buffer (get-buffer "*lsp-ui-doc*")
    (save-excursion
      (goto-char (point-min))
      (while (not (eobp))
        (let ((face (get-text-property (point) 'face)))
          (when face
            (message "Face at point %d: %s" (point) face)))
        (forward-char 1)))))

;; get pop face
(defun my/all-buffers ()
  (interactive)
  (run-with-timer 3 nil
		  (lambda ()
		    (message "All buffers: %s" (mapcar #'buffer-name (buffer-list))))))


(defun my/dump-lsp-doc-faces ()
  (interactive)
  (run-with-timer 3 nil
		  (lambda ()
		    (when-let ((buf (get-buffer " *lsp-ui-doc-*")))
		      (with-current-buffer buf
			(let (faces)
			  (goto-char (point-min))
			  (while (not (eobp))
			    (let ((f (get-text-property (point) 'face)))
			      (when f (push f faces)))
			    (forward-char))
			  (message "Faces: %s" (delete-dups faces))))))))


;; emacs-reader
;; (use-package reader
;;   :straight '(reader :type git :host codeberg :repo "MonadicSheep/emacs-reader"
;;   		     :files (:defaults "render-core.so")
;;   		     :pre-build ("make" "all")))
(use-package reader
  :mode (("\\.pdf\\'" . reader-mode)
         ("\\.epub\\'" . reader-mode)))

;; faster projectile grep
(setq projectile-generic-command "rg --files --hidden"
      projectile-indexing-method 'native)
(setq projectile-grep-command "rg --no-heading --with-filename --line-number --color never -e %s")
(use-package helm-projectile
  :ensure t
  :config
  (helm-projectile-on))

;;; ansible-lint
					; Compile regex for ansible-lint
(use-package compile
  :ensure t)
(add-to-list 'compilation-error-regexp-alist
             'yaml)
(add-to-list 'compilation-error-regexp-alist-alist
             '(yaml "^\\(.*?\\):\\([0-9]+\\)" 1 2)
             )

					; Replace make -k with ansible-lint, with an UTF-8 locale to avoid crashes
(defun ansible-lint-errors ()
  (make-local-variable 'compile-command)
  (let ((ansiblelint_command "ansible-lint ") (loc "LANG=C.UTF-8 "))
    (setq compile-command (concat loc ansiblelint_command buffer-file-name)))
  )
(add-hook 'yaml-mode-hook 'ansible-lint-errors)

;; git gutter
(use-package git-gutter
  :ensure t
  :hook (prog-mode . git-gutter-mode)
  :config
  (setq git-gutter:update-interval 0))

(use-package git-gutter-fringe
  :ensure t
  :config
  (define-fringe-bitmap 'git-gutter-fr:added [224] nil nil '(center repeated))
  (define-fringe-bitmap 'git-gutter-fr:modified [224] nil nil '(center repeated))
  (define-fringe-bitmap 'git-gutter-fr:deleted [128 192 224 240] nil nil 'bottom))

(add-hook 'after-save-hook 'git-gutter:update-all-windows)

;; git
					; (global-diff-hl-mode)

;; dashboard
(use-package dashboard
  :ensure t)
(dashboard-setup-startup-hook)
(add-to-list 'dashboard-items '(agenda) t)
(setq dashboard-set-footer nil)
(setq dashboard-init-info "")
(setq dashboard-startup-banner 'logo)
(setq dashboard-filter-agenda-entry 'dashboard-no-filter-agenda)
(setq dashboard-week-agenda t)
(setq dashboard-items '((recents . 5)
			(bookmarks . 5)
			(projects . 5)
			(agenda . 5)))

(setq org-image-actual-width nil)
(setq org-src-fontify-natively t)
(setq markdown-fontify-code-blocks-natively t)
(tool-bar-mode -1)
(tab-bar-mode 1)

;; no jump scrolling
(setq scroll-conservatively 101)

;; grammarly lsp
;;(with-eval-after-load 'flycheck
;;  (flycheck-grammarly-setup))

;;(use-package lsp-grammarly
;;  :ensure t
;;  :hook (text-mode . (lambda ()
;;                       (require 'lsp-grammarly)
;;                       (lsp))))
;;					;; or lsp-deferred

;; line numbers
(use-package linum-relative
  :ensure t)
(use-package linum-off
  :ensure t)

(defun toggle-line-nums ()
  (interactive)
  (if (eq display-line-numbers 'relative)
      (setq display-line-numbers nil)
    (setq display-line-numbers 'relative)))

(global-set-key (kbd "C-l") 'toggle-line-nums)

;; fish shell/vterm
(use-package vterm
  :ensure t)
;; (add-to-list 'load-path "~/temp/emacs-libvterm")
;; (use-package vterm
;;   :ensure t)
(setq shell-file-name "fish")
(setq vterm-eval-cmds '(("find-file" find-file)
                        ("message" message)
                        ("vterm-clear-scrollback" vterm-clear-scrollback)
                        ("dired" dired)
                        ("ediff-files" ediff-files)))

;; tmux/vterm
(setq vterm-shell "tmux new-session -A -s main")
(setq vterm-enable-mouse t)
(setq vterm-max-scrollback 10000)
(defvar vterm-cua-override-map (make-sparse-keymap))
(define-key vterm-cua-override-map (kbd "C-v") #'vterm-yank)
(add-hook 'vterm-mode-hook
	  (lambda ()
	    (setq-local emulation-mode-map-alists
			(list `((cua-mode . ,vterm-cua-override-map))))))
;; (add-hook 'vterm-mode-hook
;; 	  (lambda ()
;; 	    (local-set-key (kbd "<mouse-4>") #'vterm-send-up)
;; 	    (local-set-key (kbd "<mouse-5>") #'vterm-send-down)))
;; (add-hook 'vterm-mode-hook
;; 	  (lambda ()
;; 	    (local-set-key (kbd "<wheel-up>") #'vterm-send-up)
;; 	    (local-set-key (kbd "<wheel-down>") #'vterm-send-down)))

;; (defvar-local vterm-in-tmux-copy-mode nil)

;; (add-hook 'vterm-mode-hook
;; 	  (lambda ()
;; 	    (local-set-key (kbd "<wheel-up>")
;; 			   (lambda () (interactive)
;; 			     (unless vterm-in-tmux-copy-mode
;; 			       (vterm-send-key "a" nil nil t)
;; 			       (vterm-send-string "[")
;; 			       (setq vterm-in-tmux-copy-mode t))
;; 			     (dotimes (_ 3) (vterm-send-up))))
;; 	    (local-set-key (kbd "<wheel-down>")
;; 			   (lambda () (interactive)
;; 			     (when vterm-in-tmux-copy-mode
;; 			       (dotimes (_ 3) (vterm-send-down)))))))

(add-hook 'vterm-mode-hook
	  (lambda ()
	    (local-set-key (kbd "<wheel-up>")
			   (lambda (event) (interactive "e")
			     (let* ((pos (event-start event))
				    (col (1+ (car (posn-col-row pos))))
				    (row (1+ (cdr (posn-col-row pos)))))
			       (vterm-send-string (format "\e[<64;%d;%dM" col row)))))
	    (local-set-key (kbd "<wheel-down>")
			   (lambda (event) (interactive "e")
			     (let* ((pos (event-start event))
				    (col (1+ (car (posn-col-row pos))))
				    (row (1+ (cdr (posn-col-row pos)))))
			       (vterm-send-string (format "\e[<65;%d;%dM" col row)))))))

(define-key vterm-cua-override-map (kbd "C-c")
	    (lambda () (interactive)
	      (if (use-region-p)
		  (cua-copy-region nil)
		(vterm-send-key "c" nil nil t))))

;; cua-mode
(load "~/.emacs.d/init-cua.el")
;;(cua-mode t)

;; python google doc-string
(defun set-python-keybindings ()
  (local-set-key (kbd "C-c i") 'python-insert-docstring-with-google-style-at-point)
  )
(add-hook 'python-mode-hook 'set-python-keybindings)

;; python 8 space
(defun my/python-visual-wide-indent ()
  "Make 4-space Python indents *look* 8 wide without changing the file."
  ;; Keep the actual file using 4 spaces, no tabs.
  (setq-local indent-tabs-mode nil)
  (setq-local python-indent-offset 4)
  (setq-local tab-width 4)
  ;; Visually double the indentation using a buffer-local display spec.
  (font-lock-add-keywords
   nil
   '(("^\\( +\\)"
      (1 (list 'face nil 'display
               (make-string (* 2 (length (match-string 1))) ?\s)))))
   'append)
  (font-lock-flush))

(add-hook 'python-mode-hook #'my/python-visual-wide-indent)
;; If you use python-ts-mode (tree-sitter), also add:
(add-hook 'python-ts-mode-hook #'my/python-visual-wide-indent)

;; gas mode
;; (add-to-list 'load-path "~/.emacs.d/gas-mode")
;; (require 'gas-mode)
;; (add-to-list 'auto-mode-alist '("\\.asm\\'" . gas-mode))

;; skip message buffers
(defun next-code-buffer ()
  (interactive)
  (let (( bread-crumb (buffer-name) ))
    (next-buffer)
    (while
        (and
         (string-match-p "^\*" (buffer-name))
         (not (string-match-p "^\*vterm" (buffer-name)))
         (not ( equal bread-crumb (buffer-name) )) )
      (next-buffer))))

(defun previous-code-buffer ()
  (interactive)
  (let (( bread-crumb (buffer-name) ))
    (previous-buffer)
    (while
        (and
         (string-match-p "^\*" (buffer-name))
         (not ( equal bread-crumb (buffer-name) )) )
      (previous-buffer))))
(global-set-key [remap previous-buffer] 'previous-code-buffer)


;; dumb-jump
(add-hook 'xref-backend-functions #'dumb-jump-xref-activate)

(use-package rustic
  :ensure t
  :config
  (setq rustic-format-on-save t)
  (setq rustic-compile-backends '(cargo)))


;; native compile manually
(defun my-native-recompile ()
  "Prune eln cache and native recompile everything on `package-user-dir'."
  (interactive)
  (native-compile-prune-cache)
  (native-compile-async package-user-dir 'recursively))

(use-package lsp-mode
  :ensure t
  :defer 1
  :commands lsp
  :hook
  ((lsp-mode . lsp-enable-which-key-integration)
   (python-mode . lsp)
   (ada-mode . lsp)
   (sh-mode . lsp)
   (terraform-mode . lsp)
   (dockerfile-mode . lsp)
   (yaml-mode . lsp))
  :config
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("terraform-ls" "serve"))
		    :major-modes '(terraform-mode)
		    :server-id 'terraform-ls))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("yaml-language-server" "--stdio"))
		    :major-modes '(yaml-mode)
		    :server-id 'yaml-language-server))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("helm_ls" "serve"))
		    :major-modes '(yaml-mode)
		    :server-id 'helm_ls))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("nixd"))
		    :major-modes '(nix-mode)
		    :server-id 'nix-lsp))

  ;; (lsp-register-client
  ;;  (make-lsp-client :new-connection (lsp-stdio-connection '("basedpyright-langserver" "--stdio"))
  ;; 		    :major-modes '(python-mode)
  ;; 		    :server-id 'basedpyright))
  :custom
  ;; what to use when checking on-save. "check" is default, I prefer clippy
  (lsp-idledelay nil)
  (lsp-eldoc-render-all t)
  (lsp-debounce-full-sync-notifications-interval 1.0)
  (lsp-enable-on-type-formatting nil)
  (lsp-log-io t)
  (lsp-trace t)
  (lsp-completion-enable t)
  (lsp-enable-text-document-sync t)
  (python-indent-trigger-commands nil)
  (lsp-use-plists t)
  (lsp-keep-workspace-alive t)
  (lsp-session-file "~/.emacs.d/.lsp-session-v1")
  (lsp-file-watch-threshold 2000)
  (lsp-enable-file-watchers t)
  (lsp-enable-symbol-highlighting t)
  (lsp-completion-provider :capf)
  (lsp-enable-snippet t)
  )

(use-package lsp-ui
  :ensure t
  :after lsp-mode)

(defun lsp-booster--advice-json-parse (old-fn &rest args)
  "Try to parse bytecode instead of json."
  (or
   (when (equal (following-char) ?#)
     (let ((bytecode (read (current-buffer))))
       (when (byte-code-function-p bytecode)
         (funcall bytecode))))
   (apply old-fn args)))
(advice-add (if (progn (require 'json)
                       (fboundp 'json-parse-buffer))
                'json-parse-buffer
              'json-read)
            :around
            #'lsp-booster--advice-json-parse)

(defun lsp-booster--advice-final-command (old-fn cmd &optional test?)
  "Prepend emacs-lsp-booster command to lsp CMD."
  (let ((orig-result (funcall old-fn cmd test?)))
    (if (and (not test?)                             ;; for check lsp-server-present?
             (not (file-remote-p default-directory)) ;; see lsp-resolve-final-command, it would add extra shell wrapper
             lsp-use-plists
             (not (functionp 'json-rpc-connection))  ;; native json-rpc
             (executable-find "emacs-lsp-booster"))
        (progn
          (when-let ((command-from-exec-path (executable-find (car orig-result))))  ;; resolve command from exec-path (in case not found in $PATH)
            (setcar orig-result command-from-exec-path))
          (message "Using emacs-lsp-booster for %s!" orig-result)
          (cons "emacs-lsp-booster" orig-result))
      orig-result)))
(advice-add 'lsp-resolve-final-command :around #'lsp-booster--advice-final-command)

(use-package lsp-pyright
  :ensure t
  :custom (lsp-pyright-langserver-command "basedpyright") ;; or basedpyright
  ;;(lsp-pyright-completion-provider nil)  ;; Disable Pyright completions
  :hook (python-mode . (lambda ()
                         (require 'lsp-pyright)
                         (lsp))))  ; or lsp-deferred

;; (use-package lsp-jedi
;;  :ensure)

(setq lsp-file-watch-ignored-directories '(
					   ".mypy_cache"
					   "/**/.mypy_cache"
					   ".ruff_cache"
					   "/**/.ruff_cache"
					   ".ropeproject"
					   "/**/.ropeproject"
					   "__pycache__"
					   "/**/__pycache__"
					   "_nodes"
					   ))


(setq lsp-disabled-clients '(pylsp ruff jedi semgrep-ls))
(setq lsp-enabled-clients '(nix-lsp helm-lsp bash-ls pyright ada-ls terraform-ls terraform-lsp dockerfile-ls yaml-ls helm_ls yaml-language-server))

;; uncomment following if uncommenting main block
;; (setq lsp-ui-doc-enable nil)
;; (setq lsp-enable-symbol-highlighting nil)
;; (setq lsp-eldoc-enable-hover nil)
;; (setq lsp-headerline-breadcrumb-enable nil)

(use-package yasnippet
  :ensure
  :config
  (yas-reload-all)
  (add-hook 'prog-mode-hook 'yas-minor-mode)
  (add-hook 'text-mode-hook 'yas-minor-mode))

;; company
(use-package company
  :ensure
  :config
  (setq company-idle-delay nil)
  (setq company-minimum-prefix-length 2)
  (setq company-tooltip-limit 10)
  (setq company-async-timeout 2)
  (setq company-backends '((company-capf company-dabbrev)))
  :bind
  (:map company-active-map
        ("C-n". company-select-next)
        ("C-p". company-select-previous)
        ("M-<". company-select-first)
        ("M->". company-select-last))
  (:map company-mode-map
        ("<tab>". tab-indent-or-complete)
        ("TAB". tab-indent-or-complete)))

;; (add-hook 'after-init-hook #'company-statistics-mode)
(setq company-transformers '(company-sort-by-occurrence))
(use-package persistent-soft
  :ensure t)

(add-hook 'python-mode-hook 'company-mode)
(add-hook 'company-mode-hook
          (lambda () (local-set-key (kbd "<tab>") #'company-indent-or-complete-common)))
(add-hook 'before-save-hook 'delete-trailing-whitespace)

(defun company-yasnippet-or-completion ()
  (interactive)
  (or (do-yas-expand)
      (ignore-errors (company-complete-common))))

(defun check-expansion ()
  (save-excursion
    (if (looking-at "\\_>") t
      (backward-char 1)
      (if (looking-at "\\.") t
        (backward-char 1)
        (if (looking-at "::") t nil)))))

(defun do-yas-expand ()
  (let ((yas/fallback-behavior 'return-nil))
    (yas/expand)))

(defun tab-indent-or-complete ()
  (interactive)
  (if (minibufferp)
      (minibuffer-complete)
    (if (or (not yas/minor-mode)
            (null (do-yas-expand)))
        (if (check-expansion)
            (company-complete-common)
          (indent-for-tab-command)))))

(defadvice auto-complete-mode (around disable-auto-complete-for-python)
  (unless (eq major-mode 'python-mode) ad-do-it))

(ad-activate 'auto-complete-mode)

(use-package toml-mode :ensure)

(use-package exec-path-from-shell
  :ensure t
  :config
  (exec-path-from-shell-initialize))


(use-package fish-completion
  :ensure t
  :config
  (global-fish-completion-mode))
;; (use-package eshell-prompt-extras
;; :ensure t
;; :config
;; (setq epe-show-python-info nil)
;; )

(use-package eshell-git-prompt
  :ensure t
  :config
  (eshell-git-prompt-use-theme 'git-radar)
  )

;;(when (executable-find "lldb-mi")
;;  (use-package dap-mode
;;    :ensure
;;    :config
;;    (dap-ui-mode)
;;    (dap-ui-controls-mode 1)
;;    (require 'dap-cpptools)
;;    (require 'dap-lldb)
;;    (require 'dap-gdb-lldb)
;;    ;; installs .extension/vscode
;;    (dap-gdb-lldb-setup)
;;    (dap-register-debug-template
;;     "Rust::LLDB Run Configuration"
;;     (list :type "lldb"
;;           :request "launch"
;;           :name "LLDB::Run"
;;	   :gdbpath "rust-lldb"
;;           ;; uncomment if lldb-mi is not in PATH
;;           ;; :lldbmipath "path/to/lldb-mi"
;;           ))))

;;    (require 'dap-cpptools)


(defun rk/rustic-mode-hook ()
  ;; so that run C-c C-c C-r works without having to confirm, but don't try to
  ;; save rust buffers that are not file visiting. Once
  ;; https://github.com/brotzeit/rustic/issues/253 has been resolved this should
  ;; no longer be necessary.
  (when buffer-file-name
    (setq-local buffer-save-without-query t))
  (add-hook 'before-save-hook 'lsp-format-buffer nil t))

;; inline languagetool & vale
;;(setq langtool-language-tool-jar "~/langtool/LanguageTool-6.3/languagetool-commandline.jar")
;;(use-package langtool
;;  :ensure t)

;;(defun jz/org-mode-hook ()
;;  ;; Check grammar with langtool before save
;;  (add-hook 'before-save-hook 'langtool-check-buffer nil 'local))

;;(add-hook 'org-mode-hook 'jz/org-mode-hook)


;; platformio
;;(require 'platformio-mode)

;; Enable ccls for all c++ files, and platformio-mode only
;; when needed (platformio.ini present in project root).
;;(add-hook 'c++-mode-hook (lambda ()
;;                           (lsp-deferred)
;;                           (platformio-conditionally-enable)))

;; cpc
;;(defvar cpc-font-lock-keywords
;;  (let (
;;	(keywords '("_start" "return" "void"))
;;	(types '("real" "int" "byte" "fn" "record"))
;;	(modifiers '("shared" "copy")))
;;    `(
;;     (,(regexp-opt keywords 'words) . font-lock-keyword-face)
;;     (,(regexp-opt types 'words) . font-lock-type-face)
;;     (,(regexp-opt modifiers 'words) . font-lock-modifier-face)
;;     ("[0-9]+\.[0-9]+" . font-lock-real-face)
;;     ("[0-9]+" . font-lock-int-face)
;;     ("b[01]{1,8}" . font-lock-byte-face)
;;     ("0x[0-9a-fA-f]{1,8}" . font-lock-hex-face)
;;     ("%>.*\n" . font-lock-comment-face)
;;     ("\"[^\"]*\"" . font-lock-string-face)
;;     )))

;;(flycheck-define-checker cpc
;;  "A checker for prose"
;;  :command ("~/cpc/cpc" "--debug" "--target amd64" "--in" source)
;;  :standard-input nil
;;  :error-patterns
;;  ((error line-start (file-name) ":" line ":" column ":" (id (one-or-more (not (any ":")))) ":" (message) line-end))
;;  :modes (cpc-mode)
;;  )
;;(add-to-list 'flycheck-checkers 'cpc 'append)
;;(define-derived-mode cpc-mode prog-mode "cpc"
;;  "Major made for editing cpc"
;;  (setq font-lock-defaults
;;	'((cpc-font-lock-keywords))))

;;(add-to-list 'auto-mode-alist '("\\.cpc\\'" . cpc-mode))
;;(add-to-list 'flycheck-checkers 'cpc-mode)
;;(add-hook 'cpc-mode-hook
;;	  (lambda ()
;;	    (flycheck-mode t)
;;	    (setq-local flycheck-checker 'cpc)))

;; markdown preview pandoc
(custom-set-variables
 '(markdown-command "pandoc --no-highlight"))

;; inject mermaid.js + highlight.js into markdown previews
(setq markdown-xhtml-header-content
      "<link rel=\"stylesheet\" href=\"https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/styles/github-dark.min.css\">
<script src=\"https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/highlight.min.js\"></script>
<script type=\"module\">
  import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs';
  mermaid.initialize({ startOnLoad: false, theme: 'default' });
  document.addEventListener('DOMContentLoaded', async () => {
    const blocks = document.querySelectorAll('pre.mermaid code');
    for (const code of blocks) {
      const div = document.createElement('div');
      div.className = 'mermaid';
      div.textContent = code.textContent;
      code.closest('pre').replaceWith(div);
    }
    await mermaid.run();
    document.querySelectorAll('pre code').forEach(el => hljs.highlightElement(el));
  });
</script>")

;; vale
(flycheck-define-checker vale
  "A checker for prose"
  :command ("vale" "--output" "line" "--config=~/.emacs.d/.vale.ini"
            source)
  :standard-input nil
  :error-patterns
  ((error line-start (file-name) ":" line ":" column ":" (id (one-or-more (not (any ":")))) ":" (message) line-end))
  :modes (markdown-mode org-mode text-mode LaTeX-mode)
  )
(add-to-list 'flycheck-checkers 'vale 'append)

(setq flycheck-vale-executable "vale")
;; minted
(require 'ox-latex)
(add-to-list 'org-latex-packages-alist '("" "minted"))
(setq org-latex-listings 'minted)

;; cmake
;;(use-package basic-c-compile
;;  :ensure t)

;; psuedo-modes
;;(add-to-list 'load-path "~/.emacs.d/pseudocode-mode/")
;;(require 'pseudocode-mode)

;; multiline emphasis
(with-eval-after-load 'org
  (setcar (nthcdr 4 org-emphasis-regexp-components) 5)
  (org-set-emph-re 'org-emphasis-regexp-components org-emphasis-regexp-components))

;; auto-fold *** sections where all checkboxes are done [X]
(defun my/org-fold-completed-sections ()
  "Fold level-3 headings whose checkboxes are all checked [X]."
  (when (derived-mode-p 'org-mode)
    (save-excursion
      (org-map-entries
       (lambda ()
         (let* ((end (save-excursion (org-end-of-subtree t t) (point)))
                (body (buffer-substring-no-properties (point) end)))
           (when (and (string-match-p "\\[X\\]" body)
                      (not (string-match-p "\\[ \\]" body)))
             (if (fboundp 'org-fold-subtree)
                 (org-fold-subtree t)
               (outline-hide-subtree)))))
       "LEVEL=3"))))

(add-hook 'org-mode-hook #'my/org-fold-completed-sections)

;; org-mode export
(setq org-latex-pdf-process (list "latexmk -f -pdf -bibtex -shell-escape %f"))
;; (setq org-latex-inputenc-alist '(("utf8" . "utf8x")))
(setq org-latex-default-packages-alist (cons '("mathletters" "ucs" nil) org-latex-default-packages-alist))

(setq org-export-latex-emphasis-alist
      '(("*" "\\textbf{%s}" t)
        ("/" "\\emph{%s}" t)
        ("_" "\\underline{%s}" nil)
        ("+" "\\st{%s}" nil)
        ("=" "\\url{%s}" nil)
        ("~" "\\verb" t)))

;; xml-parse
;;(add-to-list 'load-path "~/.emacs.d/xml-parse")
;;(require 'xml-parse)

;; doxymacs
(add-to-list 'load-path "~/.emacs.d/doxymacs/")
(require 'doxymacs)
(add-hook 'c-mode-common-hook 'doxymacs-mode)

(defun my-doxymacs-font-lock-hook ()
  (if (or (eq major-mode 'c-mode) (eq major-mode 'c++-mode))
      (doxymacs-font-lock)))
(add-hook 'font-lock-mode-hook 'my-doxymacs-font-lock-hook)

;; python
;; ruff format + remove unused imports on save via apheleia
(use-package apheleia
  :demand t
  :config
  (setf (alist-get 'ruff-fix apheleia-formatters)
        '("ruff" "check" "-n" "--fix" "--fix-only"
          "--stdin-filename" filepath "-"))
  (setf (alist-get 'python-mode apheleia-mode-alist)
        '(ruff-fix ruff))
  (apheleia-global-mode +1))
(defun set-python-keybindings ()
  (local-set-key (kbd "C-c i") 'python-insert-docstring-with-google-style-at-point)
  )
(add-hook 'python-mode-hook 'set-python-keybindings)

(setq lsp-inlay-hint-enable t)

;; rust
(add-hook 'rust-mode-hook 'cargo-minor-mode)

;; fly-check
(use-package flycheck
  :ensure t)
;; :init (global-flycheck-mode))

(use-package bison-mode
  :ensure t)

(add-hook 'bison-mode-hook
	  (lambda ()
	    (flycheck-mode -1)))

(add-hook 'c-mode-hook #'flycheck-mode)
(add-to-list 'auto-mode-alist '("\\.grm\\'" . bison-mode))


(setq org-adapt-indentation t)

(with-eval-after-load 'ox-latex
  (add-to-list 'org-latex-classes
               '("cmpreport"
		 "\\documentclass{cmpreport}"
		 ("\\section{%s}" . "\\section*{%s}")
		 ("\\subsection{%s}" . "\\subsection*{%s}")
		 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
		 ("\\paragraph{%s}" . "\\paragraph*{%s}")
		 ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))))


(with-eval-after-load 'ox-latex
  (add-to-list 'org-latex-classes
	       '("ueacmpstyle"
		 "\\documentclass{ueacmpstyle}"
		 ("\\section{%s}" . "\\section*{%s}")
		 ("\\subsection{%s}" . "\\subsection*{%s}")
		 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
		 ("\\paragraph{%s}" . "\\paragraph*{%s}")
		 ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))))


(with-eval-after-load 'rust-mode
  (add-hook 'flycheck-mode-hook #'flycheck-rust-setup))

;; screenshot svg
(defun screenshot-svg ()
  "Save a screenshot of the current frame as an SVG image.
Saves to a temp file and puts the filename in the kill ring."
  (interactive)
  (let* ((filename (make-temp-file "Emacs" nil ".svg"))
         (data (x-export-frames nil 'svg)))
    (with-temp-file filename
      (insert data))
    (kill-new filename)
    (message filename)))

;; show offscreen matching paren
(show-paren-mode t)

(defvar match-paren--idle-timer nil)
(defvar match-paren--delay 0.5)
(setq match-paren--idle-timer
      (run-with-idle-timer match-paren--delay t #'blink-matching-open))

;; window transp
(defun toggle-window-transparency ()
  "Cycle the frame transparency from default to transparent."
  (interactive)
  (let ((transparency 90)
        (opacity 100))
    (if (and (not (eq (frame-parameter nil 'alpha) nil))
             (< (frame-parameter nil 'alpha) opacity))
        (set-frame-parameter nil 'alpha opacity)
      (set-frame-parameter nil 'alpha transparency))))
					;turn on transparency by default
(add-hook 'after-init-hook 'toggle-window-transparency)
					;theme loads deferred through cycle-theme config
					;default theme in cycle-themes init (and customizations.el)

;; duplicate line
(defun duplicate-line (arg)
  "Duplicate current line, leaving point in lower line."
  (interactive "*p")

  ;; save the point for undo
  (setq buffer-undo-list (cons (point) buffer-undo-list))

  ;; local variables for start and end of line
  (let ((bol (save-excursion (beginning-of-line) (point)))
        eol)
    (save-excursion

      ;; don't use forward-line for this, because you would have
      ;; to check whether you are at the end of the buffer
      (end-of-line)
      (setq eol (point))

      ;; store the line and disable the recording of undo information
      (let ((line (buffer-substring bol eol))
            (buffer-undo-list t)
            (count arg))
        ;; insert the line arg times
        (while (> count 0)
          (newline)         ;; because there is no newline in 'line'
          (insert line)
          (setq count (1- count)))
        )

      ;; create the undo information
      (setq buffer-undo-list (cons (cons eol (point)) buffer-undo-list)))
    ) ; end-of-let

  ;; put the point in the lowest line and return
  (next-line arg))
(global-set-key (kbd "C-d") 'duplicate-line)


;;; Jump to a random line
					; sburke@cpan.org

(defun goto-random-line ()
  "Go to a random line in this buffer."
					; good for electrobibliomancy.
  (interactive)
  (goto-line (1+ (random (buffer-line-count)))))

(defun buffer-line-count ()
  "Return the number of lines in this buffer."
  (count-lines (point-min) (point-max)))

;; auto close non-unique windows
(defun close-non-unique () (interactive)
       (if (= (length (delete-dups (mapcar #'window-buffer (window-list)))) 1)
	   (if (> (length (window-list)) 1)
	       (delete-other-windows)
	     )
	 )
       )
;; (advice-add 'close-non-unique :after 'kill-this-buffer)


(defun kill-this-buffer ()	; for the menu bar
  "Kill the current buffer.
When called in the minibuffer, get out of the minibuffer
using `abort-recursive-edit'.

This command can be reliably invoked only from the menu bar,
otherwise it could decide to silently do nothing."
  (interactive)
  (cond
   ;; Don't do anything when `menu-frame' is not alive or visible
   ;; (Bug#8184).
   ((not (menu-bar-menu-frame-live-and-visible-p)))

   ((menu-bar-non-minibuffer-window-p)
    (kill-buffer (current-buffer))
    (close-non-unique))
   (t
    (abort-recursive-edit))
   )
  )

;; code folding
(defvar hs-special-modes-alist
  (mapcar 'purecopy
	  '((c-mode "{" "}" "/[*/]" nil nil)
	    (c++-mode "{" "}" "/[*/]" nil nil)
	    (bibtex-mode ("@\\S(*\\(\\s(\\)" 1))
	    (java-mode "{" "}" "/[*/]" nil nil)
	    (js-mode "{" "}" "/[*/]" nil))))

(load-library "hideshow")
(global-set-key (kbd "C-=") 'hs-toggle-hiding)
(global-set-key (kbd "C-\\") 'toggle-selective-display)

(add-hook 'c-mode-common-hook   'hs-minor-mode)
(add-hook 'c-mode-common-hook   #'hs-hide-all)
(add-hook 'c-mode-hook #'hs-hide-all)
;; (add-hook 'c-mode-hook #'rmsbolt-mode)
(add-hook 'c++-mode-hook #'hs-hide-all)
(add-hook 'emacs-lisp-mode-hook 'hs-minor-mode)
(add-hook 'emacs-lisp-mode-hook #'hs-hide-all)
(add-hook 'java-mode-hook       'hs-minor-mode)
(add-hook 'lisp-mode-hook       'hs-minor-mode)
(add-hook 'perl-mode-hook       'hs-minor-mode)
(add-hook 'sh-mode-hook         'hs-minor-mode)

(global-set-key (kbd "<backtab>") 'hs-toggle-hiding)

;; normal tab inserting
(global-set-key (kbd "C-<tab>") 'tab-to-tab-stop)

(add-to-list 'load-path "~/.emacs.d/hideshow-org/hideshow-org/")
(require 'hideshow-org)
(global-set-key "\C-ch" 'hs-org/minor-mode)
(defun toggle-selective-display (column)
  (interactive "P")
  (set-selective-display
   (or column
       (unless selective-display
         (1+ (current-column))))))

(defun toggle-hiding (column)
  (interactive "P")
  (if hs-minor-mode
      (if (condition-case nil
              (hs-toggle-hiding)
            (error t))
          (hs-show-all))
    (toggle-selective-display column)))

(defun display-code-line-counts (ov)
  (when (eq 'code (overlay-get ov 'hs))
    (overlay-put ov 'help-echo
                 (buffer-substring (overlay-start ov)
 		                   (overlay-end ov)))))

(setq hs-set-up-overlay 'display-code-line-counts)

;; cpp-check
;;(add-to-list 'load-path "~/.emacs.d/flymake-cppcheck/flymake-cppcheck/")
;;(require 'flymake-cppcheck)
(add-hook 'org-mode-hook (lambda () (flycheck-select-checker 'vale)))
(add-hook 'c-mode-hook (lambda () (local-set-key (kbd "C-d") 'duplicate-line)))
(add-hook 'c++-mode-hook (lambda ()
			   (unless (derived-mode-p 'bison-mode)
			     (flycheck-select-checker 'c/c++-gcc))))
(add-hook 'c-mode-hook (lambda ()
			 (unless (derived-mode-p 'bison-mode)
			   (flycheck-select-checker 'c/c++-gcc))))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(LaTeX-command "latex -shell-escape")
 '(company-quickhelp-color-background "#4F4F4F")
 '(company-quickhelp-color-foreground "#DCDCCC")
 '(cua-mode t nil (cua-base))
 '(custom-enabled-themes '(zenburn afternoon))
 '(custom-safe-themes
   '("c335adbb7d7cb79bc34de77a16e12d28e6b927115b992bccc109fb752a365c72"
     "f366d4bc6d14dcac2963d45df51956b2409a15b770ec2f6d730e73ce0ca5c8a7"
     "4eff084a7707538827bb43132582982eeeb4756b9de551ede039ab0f4492a5fe"
     "e03f8f9767a45a97b86f9d99f325919254aa0021dbd400831e90fc9d6bc97d27"
     "37a82e6375748a7b6076f0dd051f1be99afda899f02378aa8dec4742c84946b4"
     "06b12b5e251079cfa105186201a41e7a29524d830632f3255740d6f35497f12b"
     "4be29fbff6be0f104ab527c2bec6ea3074b5ba464f2d5c5cd6b3dc4b576d0b16"
     "fa267d3f260967ec45b37118dc2943a4cf27c75bededa1627586dcb02079ee2a"
     "09cecdcf5bb84134d3fae7450b2b9ec525c30df38ebf60383fe0cf519137ca79"
     "8535eb5342110c5e8e26139d8f2fdbcabd944f4c496928e289885b5aa40e95a3"
     "721a6207312de24aec977a20b0df5e7f5616d7f0633f4bdd00a8c68b4a869619"
     "c4cecd97a6b30d129971302fd8298c2ff56189db0a94570e7238bc95f9389cfb"
     "2ce76d65a813fae8cfee5c207f46f2a256bac69dacbb096051a7a8651aa252b0"
     "2809bcb77ad21312897b541134981282dc455ccd7c14d74cc333b6e549b824f3"
     "c433c87bd4b64b8ba9890e8ed64597ea0f8eb0396f4c9a9e01bd20a04d15d358"
     "57e3f215bef8784157991c4957965aa31bac935aca011b29d7d8e113a652b693"
     default))
 '(fci-rule-color "#383838")
 ;; '(flymake-cppcheck-enable "warning,performance,information,style")
 '(global-auto-revert-mode t)
 '(neo-window-fixed-size t)
 '(neo-window-width 30)
 '(nrepl-message-colors
   '("#CC9393" "#DFAF8F" "#F0DFAF" "#7F9F7F" "#BFEBBF" "#93E0E3"
     "#94BFF3" "#DC8CC3"))
 '(org-use-sub-superscripts '{})
 '(package-selected-packages
   '(0blayout ada-mode ada-ts-mode afternoon-theme aggressive-indent
	      all-the-icons anaconda-mode annotate ansible anzu
	      arduino-mode babel bison-mode blacken
	      bnf-mode cargo cargo-mode ccls cdlatex comment-dwim-2
	      company-ansible company-jedi company-shell
	      dashboard deadgrep disaster
	      docker-compose-mode dtrt-indent dumb-jump eglot-fsharp
	      eshell-git-prompt eterm-256color exec-path-from-shell
	      fish-completion fish-mode
	      flycheck-languagetool flycheck-mypy flycheck-projectile
	      flycheck-pycheckers flycheck-rust flymake-easy flymd
	      function-args ggtags git-gutter-fringe grip-mode
	      helm-ag helm-gtags helm-project-persist
	      helm-projectile helm-rg highlight
	      highlight-doxygen hungry-delete iedit isortify
	      jedi-direx kaolin-themes kivy-mode languagetool
	      latex-extra latex-math-preview latex-unicode-math-mode
	      linum-off linum-relative lsp-jedi
	      lsp-pyright lsp-ui math-symbol-lists mips-mode neotree
	      nhexl-mode ob-async ob-fsharp ob-rust org-arbeitszeit
	      org-elp org-preview-html org-special-block-extras
	      orthodox-christian-new-calendar-holidays ox-gfm
	      persistent-soft platformio-mode projectile-codesearch
	      projectile-ripgrep projectile-speedbar pylint
	      python-docstring python-insert-docstring python-isort
	      python-mode python-tdd-mode qsharp-mode quelpa-leaf
	      quelpa-use-package rust-auto-use rustic shell-here
	      shell-pop solarized-theme theme-changer tikz toml-mode
	      treemacs-projectile undo-tree volatile-highlights vterm
	      which-key ws-butler yasnippet zig-mode zygospore))
 '(pdf-view-midnight-colors '("#DCDCCC" . "#383838"))
 '(projectile-enable-caching 'persistent)
 '(safe-local-variable-values
   '((vc-default-patch-addressee . "bug-gnu-emacs@gnu.org")
     (etags-regen-ignores "test/manual/etags/")
     (etags-regen-regexp-alist
      (("c" "objc") "/[ \11]*DEFVAR_[A-Z_ \11(]+\"\\([^\"]+\\)\"/\\1/"
       "/[ \11]*DEFVAR_[A-Z_ \11(]+\"[^\"]+\",[ \11]\\([A-Za-z0-9_]+\\)/\\1/"))))
 '(vc-annotate-background "#2B2B2B")
 '(vc-annotate-color-map
   '((20 . "#BC8383") (40 . "#CC9393") (60 . "#DFAF8F") (80 . "#D0BF8F")
     (100 . "#E0CF9F") (120 . "#F0DFAF") (140 . "#5F7F5F")
     (160 . "#7F9F7F") (180 . "#8FB28F") (200 . "#9FC59F")
     (220 . "#AFD8AF") (240 . "#BFEBBF") (260 . "#93E0E3")
     (280 . "#6CA0A3") (300 . "#7CB8BB") (320 . "#8CD0D3")
     (340 . "#94BFF3") (360 . "#DC8CC3")))
 '(vc-annotate-very-old-color "#DC8CC3")
 '(vterm-term-environment-variable "xterm-256color")
 '(warning-suppress-log-types '(((flycheck syntax-checker)))))


;; tags
(add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
(setq-default flycheck-disabled-checkers '(emacs-lisp-checkdoc))
(fa-config-default)
;; tab-nine
					;(use-package company-tabnine
					;  :ensure t)
					;(add-to-list 'company-backends #'company-tabnine)
					;(setq company-idle-delay 0)
					;(setq company-show-numbers t)

;; set Env
(let ((path (shell-command-to-string "> ")))
  (setenv "PS1" path)
  (setq exec-path
        (append
         (split-string-and-unquote path ":")
         exec-path)))

(defun my-set-title()
  (interactive)
  (sleep-for 0.1)
  (comint-send-string "*shell*"  "PS1='> '")

  (comint-send-input))

(add-hook 'shell-mode-hook (lambda () (my-set-title)))


;; Makes *scratch* empty.
(setq initial-scratch-message "")


;; remove popup messages
(add-to-list 'display-buffer-alist
             '("*message\\.*\\." display-buffer-same-window))
(add-to-list 'display-buffer-alist
	     '("*compilation*"  display-buffer-same-window))
(add-to-list 'display-buffer-alist
	     '("**Completions**"  display-buffer-same-window))
(add-to-list 'display-buffer-alist
	     '("**Help**"  display-buffer-same-window))


;; Removes *messages* from the buffer.
(setq-default message-log-max nil)
(kill-buffer "*Messages*")


;; Removes *Completions* from buffer after you've opened a file.
(add-hook 'minibuffer-exit-hook
	  '(lambda ()
             (let ((buffer "*Completions*"))
               (and (get-buffer buffer)
                    (kill-buffer buffer)))))

;; babel c
(org-babel-do-load-languages
 'org-babel-load-languages '((C . t)))
(org-babel-do-load-languages
 'org-babel-load-languages
 '((dot . t)))

(defun c-lineup-arglist-tabs-only (ignored)
  "Line up argument lists by tabs, not spaces"
  (let* ((anchor (c-langelem-pos c-syntactic-element))
         (column (c-langelem-2nd-pos c-syntactic-element))
         (offset (- (1+ column) anchor))
         (steps (floor offset c-basic-offset)))
    (* (max steps 1)
       c-basic-offset)))

(add-hook 'c-mode-common-hook
          (lambda ()
            ;; Add kernel style
            (c-add-style
             "linux-tabs-only"
             '("linux" (c-offsets-alist
                        (arglist-cont-nonempty
                         c-lineup-gcc-asm-reg
                         c-lineup-arglist-tabs-only))))))

(add-hook 'c-mode-hook
          (lambda ()
            (let ((filename (buffer-file-name)))
              ;; Enable kernel mode for the appropriate files
              (when (and filename
                         (string-match (expand-file-name "~/src/linux-trees")
                                       filename))
                (setq indent-tabs-mode t)
                (setq show-trailing-whitespace t)
                (c-set-style "linux-tabs-only")))))

(setq c-default-style "linux")
(setq mips-interpreter "/usr/lib/qtspim/bin/qtspim")
(add-to-list 'exec-path "/usr/lib/qtspim/bin")

;; nerdtree
(use-package neotree
  :ensure t)
(global-set-key [f8] 'neotree-toggle)
(setq neo-theme (if (display-graphic-p) 'arrow))
(load "~/.emacs.d/init-neotree.el")

(defun my-helm-rg-in-neotree ()
  "Use `helm-rg` to search within the selected NeoTree directory from the main buffer."
  (interactive)
  (when (neo-global--window-exists-p)  ;; Ensure NeoTree is open
    (let* ((main-buffer (current-buffer))
           (path))
      (with-selected-window (neo-global--get-window)
        (setq path (or (neo-buffer--get-filename-current-line) ;; Try selected file/folder
                       (neo-global--get-root))))  ;; Fallback to root if nil
      (when path
        ;; Temporarily set the default-directory to the selected path
        (let ((default-directory (if (file-directory-p path)
                                     path
                                   (file-name-directory path))))
          (helm-rg nil default-directory (format "Search in %s for: " path)))))))

(global-set-key (kbd "C-c s") 'my-helm-rg-in-neotree)

(setq neo-auto-indent-point t)
(setq neo-autorefresh t)

(add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")

(when (display-graphic-p)
  (require 'all-the-icons))
;; or
(use-package all-the-icons
  :if (display-graphic-p))

(use-package kaolin-themes
  :ensure t)
(load-theme 'kaolin-light t)
;; Apply treemacs customization for Kaolin themes, requires the all-the-icons package.
(kaolin-treemacs-theme)

(load-theme 'zenburn t)
;; theme changer
(setq calendar-location-name "Oulton, GB")
(setq calendar-latitude 52.49)
(setq calendar-longitude 1.72)

(let ((custom--inhibit-theme-enable nil))
  (custom-theme-set-faces
   'kaolin-light
   '(markdown-code-face ((t (:background "#272A36"))))
   '(helm-ff-file ((t (:extend nil :background "#eee8d5" :foreground "#859900" :weight normal))))
   '(org-checkbox ((t (:box (:line-width (1 . 1) :style released-button) :foreground "mint cream" :background "PaleVioletRed3"))))
   '(org-list-dt ((t (:inherit 'org-checkbox :foreground "mint cream" :underline nil))))
   ))

(let ((custom--inhibit-theme-enable nil))
  (custom-theme-set-faces
   'zenburn
   '(markdown-code-face ((t (:background "#272A36"))))
   '(helm-ff-file ((t (:extend nil :background "#eee8d5" :foreground "#859900" :weight normal))))
   '(org-table ((t (:background "#4e4f4d" :foreground "#9FC59F"))))
   '(org-list-dt ((t (:inherit 'match :foreground "#8dc0d3" :underline t))))
   ))

(enable-theme 'zenburn)
(enable-theme 'kaolin-light)

(use-package theme-changer
  :ensure t)
(change-theme 'kaolin-light 'zenburn)



(global-set-key (kbd "C-c <backspace>") 'c-hungry-delete-backward)
(global-set-key (kbd "C-c <deletechar>") 'c-hungry-delete-forward)
(put 'downcase-region 'disabled nil)
;; (global-set-key (kbd "<backtab>") #'indent-rigidly)

;; latex document classes
(add-to-list 'org-latex-classes
             '("uea"
               "\\documentclass[]{ueacmpstyle}"
               ("\\section{%s}" . "\\section*{%s}")
               ("\\subsection{%s}" . "\\subsection*{%s}")
               ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
               ("\\paragraph{%s}" . "\\paragraph*{%s}")
               ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))
             )

;; flycheck misra
(require 'flycheck)

;; (flycheck-define-checker cppcheck-misra
;;   "A Flycheck checker using cppcheck with MISRA addon."
;;   :command ("cppcheck" "--enable=all" "--inline-suppr" "--quiet"
;;             "--dump" source-original
;;             "&&"
;;             "python3 /usr/lib/x86_64-linux-gnu/cppcheck/addons/misra.py"
;;             "--rule-texts="
;;             (eval (concat (getenv "HOME") "/.emacs.d/flymake-cppcheck/flymake-cppcheck/misra_2012_Rules.txt"))
;;             (eval (concat (source-original ".dump"))))
;;   :error-patterns
;;   ((warning line-start (file-name) ":" line ":" column ":"
;;             " (" (id (one-or-more (not (any ")")))) ") "
;;             (message) line-end))
;;   :modes (c-mode c++-mode))

;; (flycheck-define-checker c/c++-misra
;;   "A C/C++ checker using cppcheck.

;; See URL `http://cppcheck.sourceforge.net/'."
;;   :command ("cppcheck" "--addon=~/.emacs.d/flymake-cppcheck/flymake-cppcheck/misra.json"
;; 	    "--xml-version=2" "--enable=all" "--suppress=unusedFunction"
;;             "-x" (eval
;;                   (pcase major-mode
;;                     (`c++-mode "c++")
;;                     (`c-mode "c")))
;;             source)
;;   :error-parser flycheck-parse-cppcheck
;;   :modes (c-mode c++-mode))

;; (add-to-list 'flycheck-checkers 'c/c++-misra)

;; (flycheck-add-next-checker 'c/c++-gcc     '(t . c/c++-cppcheck))
;; (flycheck-add-next-checker 'c/c++-cppcheck '(t . c/c++-misra))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(helm-ff-file ((t (:extend nil :background "#eee8d5" :foreground "#859900" :weight normal))))
 '(markdown-code-face ((t nil)))
 )
