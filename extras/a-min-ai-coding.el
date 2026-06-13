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

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   4. pi-coding-agent — Emacs frontend for the pi CLI (Mario Zechner).
;;;       Built from source: ~/Projects/pi-coding-agent (elisp) +
;;;       ~/Projects/pi-mono/packages/coding-agent (CLI, npm link'd to PATH).
;;;       Deps (transient, md-ts-mode, markdown-table-wrap) fetched by straight.
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package transient        :straight t)
;; Explicit recipes: both packages live on MELPA but our local recipe clone
;; (2026-01-25) predates their upstream addition. Pinning the GitHub repo
;; avoids a `straight-pull-recipe-repositories' round-trip on every fresh
;; checkout. Both are authored by dnouri (same hand as pi-coding-agent).
(use-package md-ts-mode
  :straight (md-ts-mode :type git :host github :repo "dnouri/md-ts-mode"))
(use-package markdown-table-wrap
  :straight (markdown-table-wrap :type git :host github :repo "dnouri/markdown-table-wrap"))

;; Scope provider keys to pi's subprocess only — no bare `setenv'.
;; `make-process' in pi-coding-agent--start-process inherits
;; `process-environment' at call time, so an :around advice is all we need.
;; Anthropic direct is the default (native prompt caching, no markup).
;; OpenRouter covers non-Claude models on demand via --model openrouter/...
(defun a-min/pi-coding-agent--inject-keys (orig &rest args)
  "Inject provider API keys from ~/.authinfo.gpg into pi's subprocess env.
GRACE_API_KEY is a placeholder — vLLM on grace :8100 ignores auth, but
pi's provider registration requires the env var to exist."
  (let* ((anthropic    (a-min/authinfo-apikey "api.anthropic.com"))
         (openrouter   (a-min/authinfo-apikey "openrouter.ai"))
         (wangfu-omlx  (a-min/authinfo-apikey "mcp.omlx"))
         (process-environment
          (append
           (when anthropic   (list (concat "ANTHROPIC_API_KEY="  anthropic)))
           (when openrouter  (list (concat "OPENROUTER_API_KEY=" openrouter)))
           (when wangfu-omlx (list (concat "WANGFU_OMLX_KEY="    wangfu-omlx)))
           (list "GRACE_API_KEY=local")
           process-environment)))
    (apply orig args)))

(use-package pi-coding-agent
  :load-path "~/Projects/pi-coding-agent"
  :commands (pi-coding-agent pi-coding-agent-toggle)
  :init (defalias 'pi 'pi-coding-agent)
  :bind (("C-c i i" . pi-coding-agent)
         ("C-c i t" . pi-coding-agent-toggle))
  :custom
  (pi-coding-agent-input-window-height 10)
  (pi-coding-agent-tool-preview-lines 10)
  (pi-coding-agent-context-warning-threshold 70)
  (pi-coding-agent-context-error-threshold 90)
  (pi-coding-agent-visit-file-other-window t)
  :config
  (advice-add 'pi-coding-agent--start-process
              :around #'a-min/pi-coding-agent--inject-keys))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   5. pa — Claude Code REPL in eat (Emacs mirror of the shell `pa' function)
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defvar a-min/pa-script
  (expand-file-name "~/Projects/personal-assistant/scripts/session-start.sh")
  "Path to the personal-assistant session-start script that pa() invokes.")

(defvar a-min/pa-local-base-url "http://100.111.86.53:8088"
  "Wangfu proxy endpoint for Claude Code local mode.")

(defvar a-min/pa-local-models
  '(("gemma-e4b"    . "gemma-4-e4b-it-4bit, port 8083, default, fast, 128K context")
    ("gemma-4-31b"  . "gemma-4-31b-it-4bit, port 8091, large; competes with Diego")
    ("qwen-72b"     . "Qwen2.5-72B-Instruct-4bit, port 8081, AVOID — OOM ~20K tokens"))
  "Local wangfu MLX models and their caveats (mirrors `pa --help').")

(defun a-min/pa (&optional arg)
  "Launch Claude Code in an `eat' terminal, mirroring the shell `pa' command.

Invokes ~/Projects/personal-assistant/scripts/session-start.sh which
git-pulls origin/main, diffs shared sections across claude.md /
gemini.md / agents.md, and then launches Claude Code.

With no prefix arg: cloud mode (Anthropic API, default).
With C-u: interactive — prompts for mode (cloud|local) and, if local,
the MLX model. Local mode routes through wangfu:8088 via
ANTHROPIC_BASE_URL so no data leaves the house.

Notes:
  - Local mode requires wangfu reachable via Tailscale (100.111.86.53).
  - gemma-4-31b competes with Diego for the same single-threaded MLX
    server; Diego's Telegram responses will queue behind yours.
  - Claude Code's /model selector does NOT switch local models;
    exit the eat buffer and relaunch to change model."
  (interactive "P")
  (let* ((mode  (if arg
                    (completing-read "pa mode: " '("cloud" "local") nil t)
                  "cloud"))
         (model (when (and arg (equal mode "local"))
                  (completing-read "Local model: "
                                   (mapcar #'car a-min/pa-local-models)
                                   nil t nil nil "gemma-e4b")))
         (default-directory (file-name-directory a-min/pa-script))
         (process-environment
          (append
           ;; NOTE: CLAUDE_CODE_NO_FLICKER removed 2026-04-22. Alt-screen mode
           ;; broke region-copy of AI output (alt-screen cells aren't exposed
           ;; as buffer text in eat) and the 33/100ms latency batching below
           ;; only delayed full-viewport repaints rather than coalescing them.
           ;; Net: still flickered, couldn't copy. Reverted to eat defaults.
           (if (equal mode "local")
               (list (format "ANTHROPIC_BASE_URL=%s" a-min/pa-local-base-url)
                     "ANTHROPIC_API_KEY=local"
                     (format "ANTHROPIC_MODEL=%s" (or model "gemma-e4b")))
             nil)
           process-environment))
         (buf-name (format "*pa: %s%s*" mode (if model (concat " " model) ""))))
    (switch-to-buffer (eat-make buf-name a-min/pa-script))
    (message "pa → %s%s (buffer %s)"
             mode (if model (format " / %s" model) "") buf-name)))

;; Keybinding under the AI namespace: "p" = pa
(keymap-set global-map "C-c i p" #'a-min/pa)

;; Let C-v reach Claude Code in eat buffers so its native image paste
;; (macOS clipboard → base64) works without toggling to char mode.
(with-eval-after-load 'eat
  (keymap-set eat-semi-char-mode-map "C-v" #'eat-self-input))

(provide 'a-min-ai-coding)
;;; a-min-ai-coding.el ends here
