(use-package gptel
  :config
  ;; Default backend settings
  (setq gptel-model 'gpt-4o-mini
        gptel-default-mode 'org-mode
        gptel-use-curl t
        gptel-use-tools t
        gptel-confirm-tool-calls 'always
        gptel-api-key-from-auth-source t)
  
  ;; ============================================
  ;; BACKEND DEFINITIONS
  ;; ============================================
  
  ;; Anthropic (Claude)
  (gptel-make-anthropic "Claude"
    :stream t
    :key gptel-api-key-from-auth-source)
  
  ;; Groq (fast inference)
  (gptel-make-openai "Groq"
    :host "api.groq.com"
    :endpoint "/openai/v1/chat/completions"
    :stream t
    :key gptel-api-key-from-auth-source
    :models '(llama-3.1-70b-versatile
              llama-3.1-8b-instant
              mixtral-8x7b-32768))
  
  ;; Ollama (local models)
  (gptel-make-ollama "Ollama"
    :host "localhost:11434"
    :stream t
    :models '(mistral:latest neural-chat:latest))
  ;; https://ollama.com/library/mistral:latest
  ;; https://ollama.com/library/neural-chat:latest
  
  ;; DeepSeek
  (gptel-make-deepseek "DeepSeek"
    :stream t
    :key gptel-api-key-from-auth-source)
  
  ;; Perplexity (web search capable)
  (gptel-make-perplexity "Perplexity"
    :stream t
    :key gptel-api-key-from-auth-source)
  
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
  :after gptel
  :config
  (require 'mcp-hub)
  
  ;; Configure MCP servers
  (setq mcp-hub-servers
    '(("fetch" . (:command "uvx" :args ("mcp-server-fetch")))
      ("duckduckgo" . (:command "uvx" :args ("duckduckgo-mcp-server")))
      ("filesystem" . (:command "npx" 
                      :args ("-y" "@modelcontextprotocol/server-filesystem"
                             ,(getenv "HOME"))))
      ("sequential-thinking" . (:command "npx"
                               :args ("-y" "@modelcontextprotocol/server-sequential-thinking")))))
  
  ;; Start servers on startup
  (add-hook 'after-init-hook #'mcp-hub-start-all-server))

;; Optional: gptel-mcp integration for easier tool management
(use-package gptel-mcp
  :after (gptel mcp)
  :bind (:map gptel-mode-map
              ("C-c m" . gptel-mcp-dispatch)))


(defvar my/gptel-presets
  '(("gpt4-coding" "gpt-4o" "ChatGPT" 
     "You are an expert programmer. Provide concise, working code.")
    ("claude-analysis" "claude-3-sonnet-20240229" "Claude"
     "You are a thorough analyst. Provide detailed analysis and insights.")
    ("groq-speed" "mixtral-8x7b-32768" "Groq"
     "You are helpful and concise. Prioritize speed and clarity.")
    ("local-model" "mistral:latest" "Ollama"
     "You are a helpful local assistant."))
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
