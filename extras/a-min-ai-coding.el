;;; a-min-ai-coding.el --- AI harnesses for code editing & completion -*- lexical-binding: t -*-
;;;
;;; Complements a-min-ai.el (which handles chat via gptel). This file wires
;;; three orthogonal code-editing AI tools:
;;;
;;;   1. claude-code-ide.el — agentic editing via the Claude Code CLI
;;;   2. aidermacs           — multi-file refactor via the aider Python tool
;;;   3. minuet-ai.el        — Copilot-style ghost-text completion
;;;
;;; All credentials are pulled from ~/.authinfo.gpg via auth-source.
;;; Keybindings live under the C-c i prefix (i = "AI") to avoid clashes.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Auth helper
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun a-min/authinfo-apikey (host)
  "Return the apikey for HOST from ~/.authinfo.gpg, or nil."
  (let ((info (car (auth-source-search :host host :user "apikey" :require '(:secret)))))
    (when info
      (let ((secret (plist-get info :secret)))
        (if (functionp secret) (funcall secret) secret)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   1. claude-code-ide.el — agentic editing via Claude Code CLI
;;;       Requires the `claude' CLI on PATH.
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package claude-code-ide
  :straight (claude-code-ide :host github :repo "manzaltu/claude-code-ide.el")
  :bind (("C-c i c" . claude-code-ide-menu)
         ("C-c i s" . claude-code-ide))
  :config
  ;; Expose Emacs internals (project.el, flymake, tree-sitter) to Claude
  ;; Code as MCP tools so CC can ask Emacs about the current buffer.
  (when (fboundp 'claude-code-ide-emacs-tools-setup)
    (claude-code-ide-emacs-tools-setup)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   2. aidermacs — multi-file refactor via aider
;;;       Requires the `aider' Python CLI (pipx install aider-chat).
;;;       Points at DeepSeek by default to match gptel's default model.
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package aidermacs
  :straight (aidermacs :host github :repo "MatthewZMD/aidermacs")
  :bind (("C-c i a" . aidermacs-transient-menu))
  :custom
  (aidermacs-default-model "deepseek/deepseek-chat")
  (aidermacs-auto-commits nil)              ; user controls commits
  (aidermacs-show-diff-after-change t)
  (aidermacs-use-architect-mode nil)
  :config
  ;; aider reads DEEPSEEK_API_KEY from the environment. Populate from
  ;; authinfo on first use so you don't have to export it in your shell.
  (let ((k (a-min/authinfo-apikey "api.deepseek.com")))
    (when k (setenv "DEEPSEEK_API_KEY" k))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   3. minuet-ai.el — Copilot-style ghost-text completion
;;;       Manual trigger only (not auto-suggestion) to keep API cost predictable.
;;;       Provider: OpenAI-compatible endpoint on DeepSeek.
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package minuet
  :straight (minuet :host github :repo "milanglacier/minuet-ai.el")
  :bind (("C-c i m" . minuet-show-suggestion)
         :map minuet-active-mode-map
         ("TAB"   . minuet-accept-suggestion)
         ("M-p"   . minuet-previous-suggestion)
         ("M-n"   . minuet-next-suggestion)
         ("C-g"   . minuet-dismiss-suggestion))
  :custom
  (minuet-provider 'openai-compatible)
  (minuet-n-completions 1)
  (minuet-context-window 16000)
  :config
  ;; Wire DeepSeek as the completion backend via its OpenAI-compat endpoint.
  (plist-put minuet-openai-compatible-options :end-point
             "https://api.deepseek.com/v1/chat/completions")
  (plist-put minuet-openai-compatible-options :model "deepseek-chat")
  (plist-put minuet-openai-compatible-options :api-key
             (lambda () (a-min/authinfo-apikey "api.deepseek.com"))))

(provide 'a-min-ai-coding)
;;; a-min-ai-coding.el ends here
