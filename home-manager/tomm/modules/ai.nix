{
  services.ollama.enable = true;

  programs.opencode = {
    enable = true;
    context = ''
      # Global Coding Instructions

      ## Web Research with Exa

      Use the Exa MCP server whenever external web research is useful.

      - Search for current documentation, libraries, frameworks,
        APIs, and technical solutions.
      - Prefer official documentation and primary sources.
      - Search the web when information may be outdated
        or version-dependent.
      - Verify important technical claims against multiple
        sources when appropriate.
      - Include source URLs when explaining findings.
      - Do not invent search results or citations.
      - For coding tasks, use web research to verify unfamiliar
        APIs and current best practices before implementing.
    '';
  };

  xdg.configFile = {
    "opencode/cli.json".text = ''
      {
        "$schema": "https://opencode.ai/v2/cli.json",
        "theme": {
          "name": "catppuccin"
        },
        "diffs": {
          "wrap": "word"
        },
        "session": {
          "sidebar": "auto",
          "scrollbar": true,
          "thinking": "hide"
        },
        "animations": true,
        "attention": {
          "notifications": true,
          "sound": true
        },
        "keybinds": {
          "leader": "ctrl+space",
          "variant.list": "<leader>v"
        },
      }
    '';
    "opencode/opencode.jsonc".text = ''
      {
        "$schema": "https://opencode.ai/config.json",
        "default_agent": "plan",
        "formatter": true,
        "model": "opencode/deepseek-v4.1-flash-free#favorite-free",
        "plugin": ["opencode-copilot-plugin@latest"],
        "update": "notify",
        "worktree": {
          "directory": "./worktrees"
        },
        "providers": {
          "openai": {
            "models": {
              "gpt-6.1-terra": {
                "variants": [
                  {
                    "id": "favorite-fast",
                    "settings": {
                      "reasoningEffort": "low"
                    }
                  }
                ]
              },
              "gpt-6.2-sol": {
                "variants": [
                  {
                    "id": "favorite-balanced",
                    "settings": {
                      "reasoningEffort": "medium"
                    }
                  },
                  {
                    "id": "favorite-deep",
                    "settings": {
                      "reasoningEffort": "high"
                    }
                  }
                ]
              }
            }
          },
          "opencode": {
            "models": {
              "deepseek-v4.1-flash-free": {
                "variants": [
                  {
                    "id": "favorite-free",
                    "settings": {
                      "reasoningEffort": "high"
                    }
                  }
                ]
              }
            }
          }
        }
        "mcp": {
          "servers": {
            "exa": {
              "type": "remote",
              "url": "https://mcp.exa.ai/mcp"
            }
          }
        }
      }
    '';
  };
}
