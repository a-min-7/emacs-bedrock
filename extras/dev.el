;;; Emacs Bedrock
;;;
;;; Extra config: Development tools

;;; Usage: Append or require this file from init.el for some software
;;; development-focused packages.
;;;
;;; It is **STRONGLY** recommended that you use the base.el config if you want to
;;; use Eglot. Lots of completion things will work better.
;;;
;;; This will try to use tree-sitter modes for many languages. Please run
;;;
;;;   M-x treesit-install-language-grammar
;;;
;;; Before trying to use a treesit mode.
;;;
;;; NOTE: This fork uses straight.el exclusively. All installs are handled by
;;; `straight-use-package-by-default t` set in init.el — :ensure keywords have
;;; been removed. Built-in packages are declared with :straight (:type built-in)
;;; so straight.el doesn't try to fetch them from MELPA.

;;; Contents:
;;;
;;;  - Built-in config for developers
;;;  - Version Control
;;;  - Common file types
;;;  - Eglot, the built-in LSP client for Emacs
;;;  - Templating

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Built-in config for developers
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package emacs
  :config
  ;; Treesitter config

  ;; Tell Emacs to prefer the treesitter mode
  ;; You'll want to run the command `M-x treesit-install-language-grammar' before editing.
  (setq major-mode-remap-alist
        '((yaml-mode . yaml-ts-mode)
          (bash-mode . bash-ts-mode)
          (js2-mode . js-ts-mode)
          (typescript-mode . typescript-ts-mode)
          (json-mode . json-ts-mode)
          (css-mode . css-ts-mode)
          (python-mode . python-ts-mode)))
  :hook
  ;; Auto parenthesis matching
  ((prog-mode . electric-pair-mode)))

(use-package project
  :straight (:type built-in)
  :custom
  (when (>= emacs-major-version 30)
    (project-mode-line t)))         ; show project name in modeline


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Version Control
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Magit: best Git client to ever exist
(use-package magit
  :bind (("C-x g" . magit-status)))

;; Forge for GitHub/GitLab integration
(use-package forge
  :after magit)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Common file types
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package markdown-mode
  :hook ((markdown-mode . visual-line-mode)))

(use-package yaml-mode)

(use-package json-mode)

;; Rust — rust-ts-mode is built into Emacs 29+.
(use-package rust-ts-mode
  :straight (:type built-in)
  :mode "\\.rs\\'")

;; Scala — scala-mode from NonGNU ELPA.
(use-package scala-mode
  :mode "\\.\\(scala\\|sbt\\)\\'")

;; Elixir — elixir-ts-mode is built into Emacs 30+.
(use-package elixir-ts-mode
  :straight (:type built-in)
  :mode (("\\.ex\\'"   . elixir-ts-mode)
         ("\\.exs\\'"  . elixir-ts-mode)
         ("\\.heex\\'" . heex-ts-mode)))

;; Swift — swift-mode via straight. sourcekit-lsp ships with Xcode /
;; Command Line Tools (/usr/bin/sourcekit-lsp) — no extra install needed.
(use-package swift-mode
  :mode "\\.swift\\'")

;; Emacs ships with a lot of popular programming language modes. If it's not
;; built in, you're almost certain to find a mode for the language you're
;; looking for with a quick Internet search.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Eglot, the built-in LSP client for Emacs
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Helpful resources:
;;
;;  - https://www.masteringemacs.org/article/seamlessly-merge-multiple-documentation-sources-eldoc

(use-package eglot
  ;; eglot is built into Emacs 29+. Pin to built-in so straight.el doesn't
  ;; fetch the ELPA version.
  :straight (:type built-in)
  :hook ((python-ts-mode     . eglot-ensure)
         (yaml-ts-mode       . eglot-ensure)
         (json-ts-mode       . eglot-ensure)
         (css-ts-mode        . eglot-ensure)
         (bash-ts-mode       . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (js-ts-mode         . eglot-ensure)
         (markdown-mode      . eglot-ensure)
         (rust-ts-mode       . eglot-ensure)
         (scala-mode         . eglot-ensure)
         (elixir-ts-mode     . eglot-ensure)
         (swift-mode         . eglot-ensure))
  :bind (("C-c l s" . eglot)
         ("C-c l q" . eglot-shutdown)
         ("C-c l r" . eglot-rename)
         ("C-c l a" . eglot-code-actions)
         ("C-c l f" . eglot-format-buffer))
  :custom
  (eglot-send-changes-idle-time 0.1)
  (eglot-extend-to-xref t)              ; activate eglot in referenced non-project files
  (eglot-autoshutdown t)                ; shut down server when last buffer closes
  :config
  (fset #'jsonrpc--log-event #'ignore)  ; massive perf boost — don't log every event
  ;; Elixir: `expert' (ElixirLS + Lexical + Next LS merged, Aug 2025).
  ;; Install: gh release download --repo elixir-lang/expert --pattern 'expert_darwin_arm64'
  (add-to-list 'eglot-server-programs
               '((elixir-ts-mode elixir-mode heex-ts-mode) . ("expert" "--stdio"))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Templating
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package tempel
  ;; By default, tempel looks at the file "templates" in
  ;; user-emacs-directory, but you can customize that with the
  ;; tempel-path variable:
  ;; :custom
  ;; (tempel-path (concat user-emacs-directory "custom_template_file"))
  :bind (("M-*" . tempel-insert)
         ("M-+" . tempel-complete)
         :map tempel-map
         ("C-c RET" . tempel-done)
         ("C-<down>" . tempel-next)
         ("C-<up>" . tempel-previous)
         ("M-<down>" . tempel-next)
         ("M-<up>" . tempel-previous))
  :init
  ;; Make a function that adds the tempel expansion function to the
  ;; list of completion-at-point-functions (capf).
  (defun tempel-setup-capf ()
    (add-hook 'completion-at-point-functions #'tempel-expand -1 'local))
  ;; Put tempel-expand on the list whenever you start programming or
  ;; writing prose.
  (add-hook 'prog-mode-hook 'tempel-setup-capf)
  (add-hook 'text-mode-hook 'tempel-setup-capf))
