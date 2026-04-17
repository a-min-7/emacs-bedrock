;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   a-min: customizations
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setq insert-directory-program "/opt/homebrew/bin/gls")  ;; adjust path as needed
;; (setq insert-directory-program "gls")  ;; tells Dired to use GNU ls
(setq dired-use-ls-dired t)             ;; enable --dired support


;; a-min: 2025-02-06 getting environment variables rigt
;; https://github.com/purcell/exec-path-from-shell
;; (require 'exec-path-from-shell)
;; (use-package
;;   exec-path-from-shell)
;; (dolist (var '("SSH_AUTH_SOCK" "SSH_AGENT_PID" "GPG_AGENT_INFO" "LANG"
;; 	       "LC_CTYPE" "NIX_SSL_CERT_FILE" "NIX_PATH"
;; 	       ;; Armin
;; 	       "XDG_DATA_HOME" "XDG_CONFIG_HOME" "XDG_STATE_HOME"
;; 	       "XDG_CACHE_HOME"
;; 	       "PYENV_ROOT"
;; 	       "AWS_SHARED_CREDENTIALS_FILE"
;; 	       "AWS_CONFIG_FILE"
;; 	       "AWS_VAULT_FILE_DIR"
;; 	       "UNISON"))
;;   (add-to-list 'exec-path-from-shell-variables var))

;; (when (memq window-system '(mac ns x))
;;   (exec-path-from-shell-initialize))
;; (when (daemonp)
;;   (exec-path-from-shell-initialize))
;; (use-package exec-path-from-shell
;;   :straight t  ; Use straight instead of package.el
;;   :init
;;   (setq exec-path-from-shell-variables 
;;         '("PATH" "MANPATH" "SSH_AUTH_SOCK" "SSH_AGENT_PID" "GPG_AGENT_INFO" "LANG"
;;           "LC_CTYPE" "NIX_SSL_CERT_FILE" "NIX_PATH" "XDG_DATA_HOME" 
;;           "XDG_CONFIG_HOME" "XDG_STATE_HOME" "XDG_CACHE_HOME" "PYENV_ROOT"
;;           "AWS_SHARED_CREDENTIALS_FILE" "AWS_CONFIG_FILE" "AWS_VAULT_FILE_DIR" "UNISON"))
;;   :config
;;   (when (or (memq window-system '(mac ns x)) (daemonp))
;;     (exec-path-from-shell-initialize)))
;; Manually set the most important ones to avoid the 3-second shell hang
(setenv "PATH" (concat "/opt/homebrew/bin:/opt/homebrew/sbin:" (getenv "PATH")))
(add-to-list 'exec-path "/opt/homebrew/bin")

;; Set your XDG and other variables directly
(setenv "XDG_CONFIG_HOME" (expand-file-name "~/.config"))
(setenv "XDG_CACHE_HOME" (expand-file-name "~/.cache"))
(setenv "PYENV_ROOT" (expand-file-name "~/.pyenv"))

;; ;; If you still WANT to use the package but make it faster:
;; (use-package exec-path-from-shell
;;   :straight t
;;   :init
;;   (setq exec-path-from-shell-check-startup-files nil) ; Faster: don't load .zshrc
;;   :config
;;   (when (or (memq window-system '(mac ns x)) (daemonp))
;;     (exec-path-from-shell-initialize)))
;; Manually tell straight to get the package
(straight-use-package 'exec-path-from-shell)

;; Now use use-package without the :straight keyword
(use-package exec-path-from-shell
  :init
  (setq exec-path-from-shell-check-startup-files nil)
  :config
  (when (or (memq window-system '(mac ns x)) (daemonp))
    (exec-path-from-shell-initialize)))
;; a-min: end

;; a-min
;; https://www.masteringemacs.org/article/running-shells-in-emacs-overview
(setq explicit-shell-file-name "/bin/zsh")
(setq shell-file-name "zsh")
(setq explicit-zsh-args '("--login" "--interactive"))
(defun zsh-shell-mode-setup ()
  (setq-local comint-process-echoes t))
(add-hook 'shell-mode-hook #'zsh-shell-mode-setup)
;; a-min: end


;; a-min
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(company-show-quick-access t nil nil "Customized with use-package company")
 '(custom-safe-themes
   '("fbf73690320aa26f8daffdd1210ef234ed1b0c59f3d001f342b9c0bbf49f531c"
     "57a29645c35ae5ce1660d5987d3da5869b048477a7801ce7ab57bfb25ce12d3e"
     "53b6ea82cb4aa7547d3667b5a007638ff4a2bf877883e440ff3acd82e7bbdabc"
     "2e7dc2838b7941ab9cabaa3b6793286e5134f583c04bde2fba2f4e20f2617cf7"
     "8896994441276c7ae32463776d5cbb71b51d8e3241b1b7c981306a3c4fbead07"
     default))
 '(package-selected-packages
   '(rainbow-delimiters modus-themes lsp-pyright highlight-indent-guides
			company tree-sitter-ess-r tree-sitter-langs
			with-editor yaml-mode wgrep vertico tsc
			transient svg-lib s popon orderless marginalia
			llama kind-icon f pythonic magit-section magit
			json-snatcher json-mode embark dash
			corfu-terminal corfu consult compat cape avy
			embark-consult tree-sitter auctex pet pyvenv
			flycheck pyenv-mode which-key)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
;; a-min end


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   My Customizations a-min
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; a-min: Why should I try this?
;; https://www.reddit.com/r/emacs/comments/11w2d1e/savehistmode/?tl=de
;; (use-package emacs
;;   :config
;;   (setq user-emacs-directory-macos
;; 	(expand-file-name "emacs/" (or (getenv "XDG_CACHE_HOME") "~/.cache/"))
;; 	(setq savehist-file (expand-file-name "history" user-emacs-directory-macos))))

;; (use-package emacs
;;   :custom
;;   ;; Emacs 30 and newer: Disable Ispell completion function.
;;   ;; Try `cape-dict' as an alternative.
;;   ;; (text-mode-ispell-word-completion nil)

;;   ;; Hide commands in M-x which do not apply to the current mode.  Corfu
;;   ;; commands are hidden, since they are not used via M-x. This setting is
;;   ;; useful beyond Corfu.
;;   (read-extended-command-predicate #'command-completion-default-include-p)
;;   :config
;;   (setq use-short-answers t))

(use-package emacs
  :init
  ;; 1. Use short answers (y/n instead of yes/no)
  (setq use-short-answers t)

  ;; 2. Emacs 30: Better M-x filtering
  (setq read-extended-command-predicate #'command-completion-default-include-p)

  :config
  ;; 3. RECOVERY: Reset Garbage Collection after startup is finished
  ;; This prevents Emacs from stuttering later on.
  (setq gc-cons-threshold 800000)
  
  ;; 4. RECOVERY: Re-enable Native Comp now that paths are set
  (when (fboundp 'native-comp-available-p)
    (setq native-comp-deferred-compilation t)
    (setq native-comp-jit-compilation t)))

;; (use-package org)

;; Insert templates in org-mode with =<KEY TAB=, e.g. <b TAB 
(use-package org-tempo
  ;; :ensure nil ;; ; This is the standard way to say "don't download"
  :straight nil ;; only works with `(require 'straight-x)` added to init.el
  :after org
  :config
  ;; See https://emacs.stackexchange.com/questions/52441/how-to-modify-org-structure-template-alist-after-org-mode-9-2
  (setq org-structure-template-alist
	'(("a" . "export ascii\n")
	  ("o" . "ai\n")
	  ("c" . "center\n")
	  ("C" . "comment\n")
	  ("e" . "example\n")
	  ("E" . "export")
	  ("h" . "export html\n")
	  ("l" . "export latex\n")
	  ("q" . "quote\n")
	  ("s" . "src")
	  ("v" . "verse\n")
	  ("R" . "src r")
	  ("b" . "src shell")
	  ("p" . "src python"))))


;; ;; 1. Tell straight exactly where to get the code
;; (straight-use-package 
;;  '(http :type git :host github :repo "emacs-pe/http.el"))

;; ;; 2. Use use-package only for configuration (omit the :straight keyword)
;; (use-package http
;;   :commands (http-get http-post))

(use-package http
  :straight (http :type git :host github :repo "emacs-pe/http.el"))

;; Is also usefull?
;; https://github.com/pashky/restclient.el?tab=readme-ov-file
;; https://github.com/alf/ob-restclient.el
;; https://phantomjs.org
;; https://github.com/emacsmirror/phantomjs
;; https://phantomjs.org/screen-capture.html
;; https://phantomjs.org/related-projects.html


;; ;; 1. Fetch the package manually (This bypasses the use-package parser)
;; (straight-use-package 
;;  '(ob-prolog :type git :host github :repo "ljos/ob-prolog"))

;; ;; 2. Configure it (No :straight keyword needed here anymore)
;; (use-package ob-prolog
;;   :after org)
;; is equivalent to
(use-package ob-prolog
  :straight (ob-prolog :type git :host github :repo "ljos/ob-prolog")
  :after org)
;; but in 2 seperated steps: download, build

;;; Babel
(org-babel-do-load-languages
 'org-babel-load-languages
 ;; https://org-babel.readthedocs.io/en/latest/
 ;; http://orgmode.org/worg/org-contrib/babel/languages/ob-doc-dot.html
 '(
   (dot . t) ; this line activates dot
;;   (ditaa . t) ; to create diagrams
;;   (sh  . t) ; was renamed to shell, see https://emacs.stackexchange.com/questions/43767/after-i-updated-emacs-25-1-to-26-1-org-mode-does-not-work-any-more
   (shell . t)
   (R . t) ;; http://orgmode.org/worg/org-contrib/babel/languages/ob-doc-R.html ;; Fixme: this is broken
;;   (scala . t) ;; Fixme this is broken
   (python . t)
   ;;   (ipython . t) ;; fixme: Armin 20240102 https://github.com/syl20bnr/spacemacs/issues/9941
   (js . t)
   (java . t)
   (plantuml . t)
   (sql . t)
;;   (browser . t)
;;   (http . t)
   (latex . t)
   (prolog . t) ;; https://github.com/hargettp/prolog_lsp =brew install swi-prolog=
   )
 )

;; LaTex
;; Latex support, URL: https://github.com/bsarkar321/emacs_setup
;; (pdf-loader-install)
;; (add-hook 'pdf-view-mode-hook 'pdf-view-dark-minor-mode)

;; (add-hook 'eww-mode-hook 'pdf-tools-install)

(use-package tex
  :ensure nil
  :straight nil
  :after auctcex
  ;; a-min, todo, put hook in here! But how?
  ;; :hook
  )

(add-hook 'LaTeX-mode-hook
	    (lambda()
	      (turn-on-reftex)
	      (flyspell-mode)
	      (setq TeX-auto-save t)
	      (setq TeX-parse-self t)
	      (setq TeX-view-program-selection '((output-pdf "PDF Tools"))
		    TeX-source-correlate-start-server t)
	      (setq TeX-source-correlate-method 'synctex)

	      (setq TeX-source-correlate-mode t)
	      (setq-default TeX-master nil)
	      (global-set-key (kbd "C-c C-g") 'pdf-sync-forward-search)
	      (setq reftex-plug-into-AUCTeX t)
	      (setq reftex-bibliography-commands '("bibliography" "nobibliography" "addbibresource"))
	      (define-key LaTeX-mode-map (kbd "$") 'self-insert-command)
	      )
	    )

(add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer)

;; End LaTex

;; GTD
;; http://doc.norang.ca/org-mode.org
;; or Rainer König on youtubeo
(setq org-agenda-files (list "~/Documents/org-gtd/me.org"
                             ;; "~/Documents/org-gtd/bf-ds-team.org"
                             ;; "~/Documents/org-gtd/bf-ds.org"
                             "~/Documents/org-gtd/goals.org"
                             ;; "~/Documents/org-gtd/bf-jf-tanja.org"
                             ;; "~/Documents/org-gtd/pfifferlinge.org"
			     ))

(global-set-key "\C-ca" 'org-agenda)
(global-set-key (kbd "<f6>") 'org-capture)

;; custom ids
;; https://stackoverflow.com/questions/13340616/assign-ids-to-every-entry-in-org-mode
(require 'org-id)

(add-hook 'org-capture-prepare-finalize-hook 'org-id-get-create)

(defun my/org-add-ids-to-headlines-in-file ()
  "Add ID properties to all headlines in the current file which"
;; fix me a-min missing text after which
  (interactive)
  (org-map-entries 'org-id-get-create))

(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'my/org-add-ids-to-headlines-in-file nil 'local)))

;; Fix for vertico completions, see
;; URL: https://github.com/minad/vertico/tree/main?tab=readme-ov-file#extensions
;; Alternative 2: Complete full paths
(setq org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil)

(advice-add #'org-make-tags-matcher :around #'vertico-enforce-basic-completion)
(advice-add #'org-agenda-filter :around #'vertico-enforce-basic-completion)

;; GTD END
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Shell completion
;; Install and setup native-complete using Straight
;; native-complete

(use-package native-complete
  :hook ((eshell-mode . native-shell-complete-setup)
         (shell-mode . native-shell-complete-setup)))


;;   :demand t ; Optional: Load native-complete only when needed
;;   :config
;;   ;; Configuration for native-complete goes here
;;   (global-native-complete-mode 1)
;;   ;; Optional: Configure keybindings
;;   (define-key completion-map (kbd "M-TAB") #'native-complete-at-point)
;;   ;; Optional: Configure other settings
;;   (setq native-complete-min-chars 2)
;;   ;; (setq native-complete-some-ui-setting 'some-value)
;;   )

;; ;; Configure native-complete
;; (when (require 'native-complete nil t)
;;   ;; Enable native-complete globally (you might want to enable it
;;   ;; only in specific modes by using mode-specific hooks)
;;   (global-native-complete-mode 1)

;;   ;; Optional: Configure keybindings (example for completing at point)
;;   (define-key completion-map (kbd "M-TAB") #'native-complete-at-point)

;;   ;; Optional: Configure other settings as needed
;;   ;; Example: Set minimum prefix length for completion
;;   (setq native-complete-min-chars 2)

;;   ;; Example: Customize the completion UI (if native-complete supports it)
;;   ;; (setq native-complete-some-ui-setting 'some-value)

;;   (message "native-complete installed and set up with Straight."))

;; ;; Optional: If you want to ensure native-complete is enabled for
;; ;; specific modes, you can use mode hooks like this:
;; ;; (add-hook 'python-mode-hook 'global-native-complete-mode)
;; ;; (add-hook 'emacs-lisp-mode-hook 'global-native-complete-mode)
;; ;; (add-hook 'c-mode-hook 'global-native-complete-mode)
;; ;; ... and so on for other programming modes.

;; ;; To make these changes effective, evaluate this Emacs Lisp code.
;; ;; You can do this by:
;; ;; 1. Saving it to your Emacs configuration file (e.g., ~/.emacs or ~/.config/emacs/init.el).
;; ;; 2. Restarting Emacs.
;; ;; 3. Alternatively, you can open this file in Emacs and evaluate the entire buffer
;; ;;    using `M-x eval-buffer` (or `C-x C-e` after placing the cursor at the end).

;; 20251001 Just a test for ssh with Tramp into Raspberry Pi: Still not working
;; Ensure TRAMP is loaded before customizing its variables
;; (require 'tramp)

;; (with-eval-after-load 'tramp
;;   ;; Match a simple dollar‐sign prompt
;;   (setq tramp-shell-prompt-pattern "^[^#$%>\n]*[#$%>] *"))


;; ;; 1. Force TRAMP to use plain ssh
;; (setq tramp-default-method "ssh")

;; ;; 2. Make TRAMP less chatty and more reliable
;; (setq tramp-verbose 2
;;       tramp-chunksize 2000
;;       tramp-keep-temp-directory nil)

;; ;; 3. Append your remote shell’s PATH so TRAMP finds utilities correctly
;; (with-eval-after-load 'tramp
;;   (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;; ;; 4. Don’t override your SSH config’s ControlMaster settings
;; (setq tramp-use-ssh-controlmaster-options nil)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; GPG Armin
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; GPG/EasyPG Configuration

;; Load EasyPG
(require 'epa-file)
(epa-file-enable)

;; Set GPG program path (for M2 Macs)
(setq epg-gpg-program "/opt/homebrew/bin/gpg")


;; Customize file encryption settings
(setq epa-file-select-keys nil) ; Use symmetric encryption by default
(setq epa-file-cache-passphrase-for-symmetric-encryption t)
(setq epa-file-inhibit-auto-save t) ; Don't auto-save .gpg files

;; Set file-local variable for key-based encryption
;; Example: -*- epa-file-encrypt-to: ("your-email@example.com") -*-
;; GPG END

;;; Advanced Pinentry Configuration

;; Install pinentry package (M-x package-install RET pinentry RET)
;; Or use use-package:
;; (use-package pinentry
;;   :ensure t
;;   :config
;;   ;; (setq epa-pinentry-mode 'loopback) ;; Use loopback pinentry mode for minibuffer password entry
;;   (pinentry-start))
(use-package pinentry
  :straight t
  :config
  (pinentry-start))


;; If you want Emacs to always handle password prompts internally:
;; (setenv "GPG_AGENT_INFO" nil)
;; (setenv "GPG_AGENT_INFO" foo)

;; Configure GPG and auth-source for API credentials
(setq epa-pinentry-mode 'loopback
      epa-file-enable t
      epa-file-encrypt-to "armin.monecke@gmail.com"
      epa-file-select-keys nil
      epg-gpg-program "gpg"
      epg-debug nil)

;; Cache passphrase for symmetric encryption
(setq epa-file-cache-passphrase-for-symmetric-encryption t)

;; Ensure .authinfo.gpg is checked first on macOS
(setq auth-sources (list "~/.authinfo.gpg" "~/.authinfo"))

;; Set GPG_TTY for terminal operations
(setenv "GPG_TTY" (terminal-name))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Configure auth-sources
;;; Auth-source Configuration

;; Set auth-sources to use encrypted authinfo
(setq auth-sources '("~/.authinfo.gpg"))

;; Enable debugging (disable after setup)
;; (setq auth-source-debug t)

;; Cache behavior
(setq auth-source-save-behavior 'ask)

(defun my-set-authinfo-permissions ()
  "Set secure permissions on ~/.authinfo.gpg after saving."
  (when (string-match "\\.authinfo\\.gpg\\'" buffer-file-name)
    (set-file-modes buffer-file-name #o600)))

(add-hook 'after-save-hook 'my-set-authinfo-permissions)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

