;;; ess-setup.el --- ESS Mode Configuration for Emacs 30 with straight.el

;; CORRECTED VERSION - eval-after-load for keymap binding
;; Add this to your init.el AFTER the straight.el bootstrap code

;; ============================================================================
;; CRITICAL: Add this to early-init.el to prevent native compiler errors
;; ============================================================================
;; 
;; Add the following BEFORE any use-package declarations (at top of early-init.el):
;;
;; (setq comp-deferred-compilation-deny-list '(".*ess.*"))



;; ============================================================================
;; ESS Configuration with use-package and straight.el
;; ============================================================================

(use-package ess
  :straight t
  :mode (("\\.R\\'"   . ess-r-mode)
         ("\\.r\\'"   . ess-r-mode)
         ("\\.Rmd\\'" . ess-r-mode)
         ("\\.Rnw\\'" . ess-r-mode))
  :commands (R ess-r-mode ess-mode)
  :init
  (setq ess-style 'RStudio
        ess-eval-visibly-p t
        ess-ask-for-ess-directory nil
        ess-history-file "~/.Rhistory"
        ess-indent-with-fancy-comments nil
        ess-help-own-frame 'one-for-all-no-focus
        ess-smart-operators t)

  :config
  ;; This is the magic line that defines all the maps (ess-mode-map, etc.)
  (require 'ess-site)

  ;; Now that ess-site is loaded, these variables ARE NOT void anymore
  (define-key ess-mode-map (kbd "M--") (lambda () (interactive) (insert " <- ")))
  (define-key inferior-ess-mode-map (kbd "M--") (lambda () (interactive) (insert " <- ")))
  (define-key ess-mode-map (kbd "M-P") (lambda () (interactive) (insert " |> ")))
  (define-key inferior-ess-mode-map (kbd "M-P") (lambda () (interactive) (insert " |> ")))

  ;; Handle R-specific sub-modes
  (with-eval-after-load 'ess-r-mode
    (define-key ess-r-mode-map "_" 'ess-insert-assign)
    (define-key inferior-ess-r-mode-map "_" 'ess-insert-assign))

  ;; Handle history
  (with-eval-after-load 'comint
    (define-key comint-mode-map [C-up] 'comint-previous-matching-input-from-input)
    (define-key comint-mode-map [C-down] 'comint-next-matching-input-from-input))

  ;; R LSP via the `languageserver' R package.
  ;; Install: R -e 'install.packages("languageserver")'
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '(ess-r-mode . ("R" "--slave" "-e" "languageserver::run()"))))
  (add-hook 'ess-r-mode-hook #'eglot-ensure))


;; alernative proposed by gemini
;; (use-package ess
;;   :straight t
;;   :init
;;   ;; This prevents ESS from loading too much upfront
;;   (require 'ess-site)
;;   :config
;;   ;; Optional: standard ESS tweaks for a better experience
;;   (setq ess-ask-for-ess-directory nil  ; Don't ask every time you start R
;;         ess-local-process-name "R"
;;         display-buffer-alist
;;         '(("^\\*R\\(?:[: airborne]*\\)*\\*" 
;;            (display-buffer-reuse-window display-buffer-at-bottom)
;;            (window-height . 0.3)))))


;; ============================================================================
;; Usage & Troubleshooting
;; ============================================================================

;; Start R:
;;   M-x R

;; Key bindings in R script (.R file):
;;   C-c C-n     - Send line to R and move next
;;   C-c C-c     - Send region/paragraph/function
;;   C-c C-b     - Send entire buffer
;;   C-c C-z     - Switch script ↔ R console
;;   _           - Insert assignment operator (<-)

;; In R console:
;;   C-up/down   - History search
;;   ,           - ESS menu

;; TROUBLESHOOTING:
;; Issue: "Symbol's value as variable is void: ess-r-mode-map"
;; Fix: Ensure eval-after-load block is in :config section

;; Issue: Native compiler errors on macOS
;; Fix: Add to early-init.el:
;;   (setq comp-deferred-compilation-deny-list '(".*ess.*"))

;; Issue: R not found
;; Fix: Add to init.el:
;;   (setq inferior-ess-r-program "/opt/homebrew/bin/R")  ;macOS
;;   (setq inferior-ess-r-program "/usr/bin/R")           ;Linux
;;   (setq inferior-ess-r-program "C:/Program Files/R/R-4.x.x/bin/R.exe")  ;Windows

;; ============================================================================
;; Remote ESS R Sessions over TRAMP
;; ============================================================================

;; Usage:
;; M-x R REMOTE
;; Or create a custom command for a specific host
(defun my/ess-remote-R (host &optional dir)
  "Start a remote R session on HOST using TRAMP."
  (interactive
   (list
    (read-string "SSH host alias: " "mm-witt")
    (read-string "Remote Directory: " "~/R")))
  (let ((default-directory (format "/ssh:%s:%s" host dir))
        ;; (inferior-ess-r-program "/usr/bin/R")) ; The path TO R on the REMOTE machine
	(inferior-ess-r-program "R")) ; The path TO R on the REMOTE machine
    (R)
    (message "Started remote R session on %s" host)))

(defun my/ess-remote-R-mm-witt ()
  "Start remote R on mm-witt using TRAMP."
  (interactive)
  (my/ess-remote-R "mm-witt" "~/R"))

(global-set-key (kbd "<f5>") 'my/ess-remote-R-mm-witt)

(defun my/ess-remote-R-u00002 ()
  "Start remote R on Wangfu using TRAMP."
  (interactive)
  (my/ess-remote-R "wangfu" "~/Projects/u00002_R"))


;; For plots to show on remote
(setq ess-plot-device 'png)
(setq ess-plot-type 'cairo)
(setq ess-plot-show t)
;;
(setq ess-r-graphics-device-name "png")
(setq ess-r-graphics-device-args '(:type "cairo"))
(setq ess-r-graphics-directory "~/.ess-graphics/")

;; If nothing shows. Additionally run:
;; options(device = function(...) {
;;   png(type = "cairo", ...)
;; })
;; on the reomte R session
;; Eventually run
;; M-x ess-plot-toggle


(provide 'ess-setup)
;;; ess-setup.el ends here

