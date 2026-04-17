;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Stan in Emacs - Using straight.el
;; URL: https://github.com/stan-dev/stan-mode
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; stan-mode.el
(use-package stan-mode
  :straight t
  :mode ("\\.stan\\'" . stan-mode)
  :hook (stan-mode . stan-mode-setup)
  ;;
  :config
  ;; The officially recommended offset is 2.
  (setq stan-indentation-offset 2)

  ;; Stan LSP (stan-language-server by tomatitito, released Oct 2025).
  ;; Install:
  ;;   gh release download --repo tomatitito/stan-language-server \
  ;;     --pattern '*darwin-arm64*' -O ~/bin/stan-language-server
  ;;   chmod +x ~/bin/stan-language-server
  ;; Experimental — the LSP is new; if flaky, disable the add-hook below.
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '(stan-mode . ("stan-language-server" "--stdio"))))
  (add-hook 'stan-mode-hook #'eglot-ensure))

;;; company-stan.el
(use-package company-stan
  :straight t
  :hook (stan-mode . company-stan-setup)
  ;;
  :config
  ;; Whether to use fuzzy matching in `company-stan'
  (setq company-stan-fuzzy nil))

;;; eldoc-stan.el
(use-package eldoc-stan
  :straight t
  :hook (stan-mode . eldoc-stan-setup)
  ;;
  :config
  ;; No configuration options as of now.
  )

;;; flycheck-stan.el
(use-package flycheck-stan
  :straight t
  ;; Add a hook to setup `flycheck-stan' upon `stan-mode' entry
  :hook ((stan-mode . flycheck-stan-stanc2-setup)
         (stan-mode . flycheck-stan-stanc3-setup))
  :config
  ;; A string containing the name or the path of the stanc2 executable
  ;; If nil, defaults to `stanc2'
  (setq flycheck-stanc-executable nil)
  ;; A string containing the name or the path of the stanc2 executable
  ;; If nil, defaults to `stanc3'
  (setq flycheck-stanc3-executable nil))

;;; stan-snippets.el
(use-package stan-snippets
  :straight t
  :hook (stan-mode . stan-snippets-initialize)
  ;;
  :config
  ;; No configuration options as of now.
  )

;;; ac-stan.el (Not on MELPA; Need manual installation)
;; For straight.el with manual installation from GitHub:
(use-package ac-stan
  :straight (ac-stan :type git :host github :repo "stan-dev/stan-mode" :files ("ac-stan/*.el"))
  ;; Delete the line below if using.
  :disabled t
  :hook (stan-mode . stan-ac-mode-setup)
  ;;
  :config
  ;; No configuration options as of now.
  )
