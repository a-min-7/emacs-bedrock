;;; csv-mode-setup.el --- CSV Mode Configuration with straight.el

;; Add this to your init.el AFTER the straight.el bootstrap and use-package setup

;; ============================================================================
;; CSV Mode Configuration
;; ============================================================================

(use-package csv-mode
  ;; File mode associations for CSV and TSV files
  :mode (("\\.csv\\'" . csv-mode)
         ("\\.tsv\\'" . csv-mode))

  ;; Lazy load only when opening CSV files
  :commands (csv-mode csv-align-fields csv-unalign-fields)

  :init
  ;; Default separator is comma; set to tab for .tsv files in :config if needed
  (setq csv-separators '(","))

  :config
  ;; Enable field index display in mode line (shows current field number)
  (setq csv-field-index-mode t)

  ;; Alignment settings
  ;; Auto-align fields when opening CSV file
  ;; (add-hook 'csv-mode-hook 'csv-align-mode)

  ;; Better visualization: truncate long lines and hide separators in aligned mode
  (add-hook 'csv-mode-hook
            (lambda ()
              ;; Truncate lines for better navigation
              (setq-local truncate-lines t)
              ;; Optional: Set header line to show field names
              ;; (setq-local header-line-format "Fields")))

  ;; Optional: Auto-detect separator on file load
  ;; This guesses whether separator is comma, tab, semicolon, etc.
  ;; (add-hook 'csv-mode-hook 'csv-guess-set-separator)

  ;; Optional: Keybindings for common CSV operations
  ;; These are already available by default but shown here as reference:
  ;;   C-c C-s   - Sort fields (csv-sort-fields)
  ;;   C-c C-n   - Sort numeric fields (csv-sort-numeric-fields)
  ;;   C-c C-r   - Reverse region (csv-reverse-region)
  ;;   C-c C-k   - Kill fields (csv-kill-fields)
  ;;   C-c C-y   - Yank fields (csv-yank-fields)
  ;;   C-c C-a   - Align fields (csv-align-fields)
  ;;   C-c C-u   - Unalign fields (csv-unalign-fields)
  ;;   C-c C-t   - Transpose rows/columns (csv-transpose)
  ;;   C-c C-v   - Toggle invisibility (csv-toggle-invisibility)
	      )
	    )
  )
;; ============================================================================
;; Optional: Casual CSV (Transient menu for CSV mode)
;; ============================================================================

;; Uncomment to enable a menu-driven interface for CSV commands
;; Install with straight: (use-package casual :straight t)
;; Then in CSV mode, press ? to see available commands

;; (use-package casual
;;   :after csv-mode
;;   :bind (:map csv-mode-map
;;           ("?" . casual-csv-tmenu)))

;; ============================================================================
;; Usage Tips
;; ============================================================================

;; Opening and navigating CSV files:
;;   - Open any .csv or .tsv file normally
;;   - csv-mode auto-loads with syntax highlighting

;; Field alignment:
;;   C-c C-a     - Align all fields into columns for visual editing
;;   C-c C-u     - Unalign (restore original formatting)
;;   M-x csv-align-mode  - Toggle auto-alignment mode

;; Sorting:
;;   C-c C-s     - Sort selected rows by a specific field (lexicographic)
;;   C-c C-n     - Sort selected rows by a specific field (numeric)
;;   C-c C-r     - Reverse order of selected rows

;; Field operations:
;;   C-c C-k     - Kill (cut) specific field(s) in selected rows
;;   C-c C-y     - Yank (paste) previously killed field(s)
;;   C-c C-t     - Transpose: swap rows and columns

;; Other:
;;   M-x csv-set-separator        - Manually set field separator
;;   M-x csv-guess-set-separator  - Auto-detect separator
;;   C-c C-v     - Toggle field separator visibility (when aligned)

;; ============================================================================
;; Performance Tips
;; ============================================================================

;; For large CSV files (>100 MB):
;;   - Disable csv-align-mode (it processes entire file)
;;   - Use external tools (cut, awk, sed) for heavy processing
;;   - Consider opening in read-only mode for viewing

;; CSV mode performs best on files under 50 MB

;; ============================================================================
;; Configuration Examples
;; ============================================================================

;; Example 1: Auto-align on CSV mode startup
;; (add-hook 'csv-mode-hook 'csv-align-mode)

;; Example 2: Auto-detect separator and align
;; (add-hook 'csv-mode-hook
;;           (lambda ()
;;             (csv-guess-set-separator)
;;             (csv-align-mode)))

;; Example 3: Custom keybinding for frequent operation
;; (define-key csv-mode-map (kbd "C-c C-c") 'csv-align-fields)

;; Example 4: Disable line wrapping and show field index
;; (add-hook 'csv-mode-hook
;;           (lambda ()
;;             (setq-local wrap-prefix " ")
;;             (setq csv-field-index-mode t)))

(provide 'csv-mode-setup)
;;; csv-mode-setup.el ends here


(use-package casual
  :after csv-mode
  :bind (:map csv-mode-map
          ("?" . casual-csv-tmenu)))
