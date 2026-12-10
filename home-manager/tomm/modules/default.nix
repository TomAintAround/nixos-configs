{
  pkgs,
  lib,
  config,
  inputs,
  system,
  userVars,
  ...
}: {
  imports = [
    inputs.nix-index-database.homeModules.default
    inputs.helium.homeModules.default

    ./customOptions.nix
    ./des-wms
    ./des-wms/hyprland.nix
    ./mpv
    ./themes
    ./yazi
    # ./alacritty.nix
    ./btop.nix
    # ./firefox.nix
    ./fish.nix
    ./fzf.nix
    ./git.nix
    ./kitty.nix
    ./lazygit.nix
    # ./librewolf.nix
    ./music.nix
    ./neovim.nix
    ./scripts.nix
    ./tmux.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.gc = {
    dates = "daily";
    automatic = true;
    options = "--delete-older-than 14d";
  };

  home = {
    username = "${userVars.username}";
    homeDirectory = "/home/${userVars.username}";
    stateVersion = "24.05";
    preferXdgDirectories = true;

    language = let
      pt = "pt_PT.UTF-8";
      # en = "en_GB.UTF-8";
      es = "es_ES.UTF-8";
    in {
      address = pt;
      base = es;
      collate = es;
      ctype = es;
      measurement = es;
      messages = es;
      monetary = pt;
      name = pt;
      numeric = es;
      paper = pt;
      telephone = pt;
      time = es;
    };

    sessionVariables = {
      # Default Apps
      OPENER = "xdg-open";
      VISUAl = "nvim";
      EDITOR = "nvim";
      PAGER = "bat --paging=always";
      TERMINAL = "kitty";
      READER = "libreoffice --draw";
      BROWSER = "helium";
      IMAGE_EDITOR = "gimp";
      AUDIO_PLAYER = "mpv";
      VIDEO_PLAYER = "mpv";
      FILE_MANAGER = "yazi";

      # Paths
      GOPATH = "${config.xdg.dataHome}/go";
      WINEPREFIX = "${config.xdg.dataHome}/wine";

      # Fixes
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    packages = with pkgs; [
      act
      bitwarden-cli
      bottles
      cpu-x
      exiftool
      eza
      ffmpeg-full
      file
      gimp
      imagemagick
      jq
      killall
      libnotify
      libreoffice
      libsecret
      nh
      nix-tree # View all package dependencies
      nix-update
      nurl # Query data from a Github repo
      p7zip
      parallel
      popsicle
      qbittorrent
      ripdrag # Drag-and-drop for the terminal
      ripgrep # Grep but better
      seahorse # Secrets manager
      sshfs
      stremio-linux-shell
      thunderbird
      unar
      unrar-wrapper # Extrach RAR files
      unzip
      vscode
      wireguard-tools
      wget
      zip
    ];
  };

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = true;
    };
    mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/http" = ["helium.desktop"];
        "x-scheme-handler/https" = ["helium.desktop"];
      };
    };
    configFile."monitorsConfig.json".text = builtins.toJSON config.monitors;
  };

  programs = {
    home-manager.enable = true;
    man.generateCaches = lib.mkForce false;

    bat = {
      enable = true;
      config = {
        color = "always";
        italic-text = "always";
        wrap = "never";
        style = "default";
      };
      extraPackages = with pkgs.bat-extras; [
        batman
      ];
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    fd = {
      enable = true;
      hidden = true;
      extraOptions = ["--color='always'"];
    };

    helium = {
      enable = true;
      package = inputs.helium.packages.${system}.default;
      policies.ClearBrowsingDataOnExitList = [
        "browsing_history"
        "download_history"
        # "cookies_and_other_site_data"
        "cached_images_and_files"
        "password_signin"
        "autofill"
        # "site_settings"
        "hosted_app_data"
      ];
    };

    nix-index.enable = true;
    nix-index-database.comma.enable = true;

    opencode.enable = true;

    vesktop = {
      enable = true;
      settings = {
        discordBranch = "stable";
        minimizeToTray = false;
        arRPC = true;
        enableSplashScreen = false;
        hardwareVideoAcceleration = true;
      };
    };

    zoxide = {
      enable = true;
      options = [
        "--cmd cd"
      ];
    };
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
        },
        "update": "notify",
        "worktree": {
          "directory": "./worktrees"
        }
      }
    '';
  };

  services = {
    easyeffects = {
      enable = true;
      preset = "Default";
    };

    kdeconnect = {
      enable = true;
      indicator = true;
    };

    ollama.enable = true;
  };
}
