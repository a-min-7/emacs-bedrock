;;; a-min-prolog.el --- SWI-Prolog via sweeprolog -*- lexical-binding: t -*-
;;;
;;; sweeprolog (by Eshel Yaron) embeds SWI-Prolog into Emacs via its C FFI.
;;; It drives semantic analysis directly — deeper than any LSP could provide
;;; for Prolog's homoiconic, assert/retract-heavy semantics. SWI-Prolog's
;;; own FAQ recommends sweeprolog over any LSP approach, so this file
;;; deliberately does NOT wire eglot.
;;;
;;; External dependency: SWI-Prolog itself.
;;;   brew install swi-prolog

(use-package sweeprolog
  :straight t
  :mode (("\\.pl\\'"  . sweeprolog-mode)
         ("\\.plt\\'" . sweeprolog-mode)
         ("\\.pro\\'" . sweeprolog-mode))
  :config
  ;; Live diagnostics via flymake.
  (add-hook 'sweeprolog-mode-hook #'flymake-mode))

(provide 'a-min-prolog)
;;; a-min-prolog.el ends here
