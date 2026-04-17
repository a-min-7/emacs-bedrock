;;; a-min-ai.el --- gptel + MCP client -*- lexical-binding: t -*-
;;;
;;; LLM chat and in-buffer assistant via gptel, with MCP tool integration.
;;; Keys come from ~/.authinfo.gpg via auth-source.

(use-package gptel
  :config
  ;; Default model set here; default backend is pinned below after
  ;; the DeepSeek backend is defined (deepseek-chat: cheap, fast,
  ;; tool-capable; reasoner reserved for the deepseek-reason preset).
  ;;
  ;; All keys come from ~/.authinfo.gpg via auth-source. Each backend
  ;; uses its own :host to look up `machine <host> login apikey`.
  ;; gptel-api-key is the fallback for the built-in ChatGPT backend.
  (setq gptel-model 'deepseek-chat
        gptel-default-mode 'org-mode
        gptel-use-curl t
        gptel-use-tools t
        gptel-confirm-tool-calls 'always
        gptel-api-key #'gptel-api-key-from-auth-source)

  ;; ============================================
  ;; BACKEND DEFINITIONS
  ;; ============================================

  ;; Anthropic (Claude)
  (gptel-make-anthropic "Claude"
    :stream t
    :key #'gptel-api-key-from-auth-source)

  ;; Groq (fast inference)
  (gptel-make-openai "Groq"
    :host "api.groq.com"
    :endpoint "/openai/v1/chat/completions"
    :stream t
    :key #'gptel-api-key-from-auth-source
    :models '(llama-3.3-70b-versatile
              llama-3.1-8b-instant
              deepseek-r1-distill-llama-70b))

  ;; DeepSeek
  (gptel-make-deepseek "DeepSeek"
    :stream t
    :key #'gptel-api-key-from-auth-source)

  ;; Perplexity (web search capable)
  (gptel-make-perplexity "Perplexity"
    :stream t
    :key #'gptel-api-key-from-auth-source)

  ;; Pin DeepSeek as the default backend now that it's defined.
  (setq gptel-backend (gptel-get-backend "DeepSeek"))

  ;; Local MLX template. Disabled by default: wangfu runs Diego on Gemma-4-31B
  ;; (:8082) and Qwen72B is offloaded; e4b on :8083 was also unloaded (R22).
  ;; Sharing :8082 with Diego risks KV-cache contention + OOM (R23). Uncomment
  ;; and point at a dedicated MLX instance if one becomes available.
  ;; (gptel-make-openai "MLX-wangfu"
  ;;   :host "Wangfu.local:8083"
  ;;   :protocol "http"
  ;;   :endpoint "/v1/chat/completions"
  ;;   :stream t
  ;;   :key "none"
  ;;   :models '(gemma-4-e4b gemma-4-31b))

  ;; Ollama backend kept as template; uncomment + edit if you start Ollama locally.
  ;; (gptel-make-ollama "Ollama"
  ;;   :host "localhost:11434"
  ;;   :stream t
  ;;   :models '(mistral:latest neural-chat:latest))

  ;; ============================================
  ;; TOOL DEFINITIONS (Agentic Capabilities)
  ;; ============================================

  (setq gptel-tools
    (list
      ;; Read buffer contents
      (gptel-make-tool
        :name "read_buffer"
        :function (lambda (buffer)
                    (with-current-buffer buffer
                      (buffer-substring-no-properties (point-min) (point-max))))
        :description "Return the contents of an Emacs buffer"
        :args (list '(:name "buffer"
                     :type string
                     :description "The buffer name"))
        :category "emacs")

      ;; Create files
      (gptel-make-tool
        :name "create_file"
        :function (lambda (path filename content)
                    (let ((full-path (expand-file-name filename path)))
                      (with-temp-buffer
                        (insert content)
                        (write-file full-path))
                      (format "Created %s in %s" filename path)))
        :description "Create a new file with content"
        :args (list '(:name "path" :type string
                     :description "Directory for the file")
                   '(:name "filename" :type string
                     :description "Filename to create")
                   '(:name "content" :type string
                     :description "File content"))
        :category "filesystem")

      ;; List directory contents
      (gptel-make-tool
        :name "list_directory"
        :function (lambda (path)
                    (mapconcat #'identity
                              (directory-files path nil "^[^.]" t)
                              "\n"))
        :description "List contents of a directory"
        :args (list '(:name "path" :type string
                     :description "Directory path"))
        :category "filesystem")

      ;; Execute shell commands (use cautiously!)
      (gptel-make-tool
        :name "shell_command"
        :function (lambda (command)
                    (shell-command-to-string command))
        :description "Execute a shell command and return output"
        :args (list '(:name "command" :type string
                     :description "Shell command to execute"))
        :category "system"))))


(use-package mcp
  :straight (mcp :host github :repo "lizqwerscott/mcp.el")
  :after gptel
  :config
  (require 'mcp-hub)

  ;; Configure MCP servers. Backtick + unquote so ,(getenv "HOME") evaluates.
  (setq mcp-hub-servers
    `(("fetch"              . (:command "uvx" :args ("mcp-server-fetch")))
      ("duckduckgo"         . (:command "uvx" :args ("duckduckgo-mcp-server")))
      ("filesystem"         . (:command "npx"
                              :args ("-y" "@modelcontextprotocol/server-filesystem"
                                     ,(getenv "HOME"))))
      ("sequential-thinking" . (:command "npx"
                                :args ("-y" "@modelcontextprotocol/server-sequential-thinking")))))

  ;; Start servers on startup
  (add-hook 'after-init-hook #'mcp-hub-start-all-server))

;; gptel-mcp integration for easier tool management
(use-package gptel-mcp
  :straight (gptel-mcp :host github :repo "lizqwerscott/gptel-mcp.el")
  :after (gptel mcp)
  :bind (:map gptel-mode-map
              ("C-c m" . gptel-mcp-dispatch)))


(defvar my/gptel-presets
  '(("haiku-quick" "claude-haiku-4-5" "Claude"
     "You are concise. One paragraph max.")
    ("sonnet-analysis" "claude-sonnet-4-6" "Claude"
     "You are a thorough analyst. Provide detailed analysis and insights.")
    ("groq-speed" "llama-3.3-70b-versatile" "Groq"
     "You are helpful and concise. Prioritize speed and clarity.")
    ("deepseek-reason" "deepseek-reasoner" "DeepSeek"
     "Think step by step. Show your reasoning."))
  "Preset combinations of model, backend, and system prompt.")

(defun my/gptel-switch-preset (preset)
  "Switch to a gptel preset configuration."
  (interactive (list (completing-read
                      "Select preset: "
                      (mapcar #'car my/gptel-presets)
                      nil t)))
  (let ((config (assoc preset my/gptel-presets)))
    (setq gptel-model (intern (nth 1 config))
          gptel-backend (gptel-get-backend (nth 2 config))
          gptel--system-message (nth 3 config))
    (message "Switched to preset: %s" preset)))

;; Bind to a key for quick access
(keymap-set global-map "C-c G" #'my/gptel-switch-preset)
