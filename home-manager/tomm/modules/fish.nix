{
  pkgs,
  config,
  ...
}: {
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      # Greeting
      set fish_greeting ""

      # Vi Mode
      fish_vi_key_bindings
      set fish_cursor_default block
      set fish_cursor_insert line
      set fish_cursor_replace_one underscore
      set fish_cursor_visual block

      # Keybindings
      bind ctrl-f 'commandline -f kill-whole-line && "$FILE_MANAGER" && commandline -f execute'
      bind -M insert ctrl-f 'commandline -f kill-whole-line && "$FILE_MANAGER" && commandline -f execute'
      bind -M visual ctrl-f 'commandline -f kill-whole-line && "$FILE_MANAGER" && commandline -f execute'
      bind ctrl-e 'commandline -f kill-whole-line && "$EDITOR" . && commandline -f execute'
      bind -M insert ctrl-e 'commandline -f kill-whole-line && "$EDITOR" . && commandline -f execute'
      bind -M visual ctrl-e 'commandline -f kill-whole-line && "$EDITOR" . && commandline -f execute'
      bind ctrl-p 'commandline -f kill-whole-line && packMgr . && commandline -f execute'
      bind -M insert ctrl-p 'commandline -f kill-whole-line && packMgr . && commandline -f execute'
      bind -M visual ctrl-p 'commandline -f kill-whole-line && packMgr . && commandline -f execute'
      bind ctrl-g 'commandline -f kill-whole-line && ${pkgs.lazygit}/bin/lazygit && commandline -f execute'
      bind -M insert ctrl-g 'commandline -f kill-whole-line && ${pkgs.lazygit}/bin/lazygit && commandline -f execute'
      bind -M visual ctrl-g 'commandline -f kill-whole-line && ${pkgs.lazygit}/bin/lazygit && commandline -f execute'
      bind ctrl-o 'commandline -f kill-whole-line && ${pkgs.opencode}/bin/opencode && commandline -f execute'
      bind -M insert ctrl-o 'commandline -f kill-whole-line && ${pkgs.opencode}/bin/opencode && commandline -f execute'
      bind -M visual ctrl-o 'commandline -f kill-whole-line && ${pkgs.opencode}/bin/opencode && commandline -f execute'
      bind alt-a 'fish_commandline_prepend checkArgs'
      bind -M insert alt-a 'fish_commandline_prepend checkArgs'
      bind -M visual alt-a 'fish_commandline_prepend checkArgs'

      # Done Plugin
      set -a __done_exclude '^pgrep'

      ${
        if config.programs.tmux.enable
        then ''
          # Tmux
          set tmuxSession default
          if ! tmux has-session -t "$tmuxSession" 2>/dev/null
          	tmux new-session -d -s "$tmuxSession"
          end
          tmux attach-session -t "$tmuxSession" 2>/dev/null
        ''
        else "# Tmux is disabled"
      }
    '';

    # TODO: add when possible
    # binds = {
    #   fileManager = {
    #     name = "ctrl-f";
    #     command = "commandline -f kill-whole-line && "$FILE_MANAGER" && commandline -f execute";
    #   };
    #   editor = {
    #     name = "ctrl-e";
    #     command = "commandline -f kill-whole-line && "$EDITOR" && commandline -f execute";
    #   };
    #   packMgr = {
    #     name = "ctrl-p";
    #     command = "commandline -f kill-whole-line && packMgr && commandline -f execute";
    #   };
    #   lazygit = {
    #     name = "ctrl-g";
    #     command = "commandline -f kill-whole-line && ${pkgs.lazygit}/bin/lazygit && commandline -f execute";
    #   };
    #   opencode = {
    #     name = "ctrl-o";
    #     command = "commandline -f kill-whole-line && ${pkgs.opencode}/bin/opencode && commandline -f execute";
    #   };
    #   checkArgs = {
    #     name = "alt-a";
    #     command = "fish_commandline_prepend checkArgs";
    #   };
    # };

    functions =
      {
        reload = {
          description = "Reload fish";
          body = "clear && exec fish";
        };

        asciiValue = {
          description = "Check how arguments expand";
          body = ''
            if test (count "$argv") -lt 1
                echo "Expected an argument"
                return 1
            end

            if test (string length "$argv[1]") -gt 1
                echo "Warning: only considering the first character"
            end

            printf '%d\n' \'"$argv[1]"
          '';
        };

        arduino-eject = {
          description = "Compile and upload arduino file into Arduino and open the serial monitor";
          body = ''
            set file "$argv"[1]
            set usb "$argv"[2]
            set fqbn "$argv"[3]

            arduino-cli compile --fqbn "$fqbn" "$file"
            and arduino-cli upload -p "$usb" --fqbn "$fqbn" "$file"
            and arduino-cli monitor -p "$usb" --fqbn "$fqbn"
          '';
        };

        checkArgs = {
          description = "Check how arguments expand";
          body = "echo \"$argv\"";
        };

        flatclean = {
          description = "Removes orphaned flatpaks";
          wraps = "${pkgs.flatpak}/bin/flatpak uninstall --unused";
          body = "${pkgs.flatpak}/bin/flatpak uninstall --unused";
        };

        flatcountapp = {
          description = "Counts how many flatpak apps there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '(${pkgs.flatpak}/bin/flatpak list --app | count)' flatpak applications\n' \"$argv\"";
        };

        flatcount = {
          description = "Counts how many flatpaks there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '$(${pkgs.flatpak}/bin/flatpak list | count)' flatpaks\n' \"$argv\"";
        };

        flatcountrun = {
          description = "Counts how many flatpak runtimes there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '$(${pkgs.flatpak}/bin/flatpak list --runtime | count)' flatpak runtimes\n' \"$argv\"";
        };

        flatinfo = {
          description = "Prints info about a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak info";
          body = "${pkgs.flatpak}/bin/flatpak info \"$argv\"";
        };

        flatins = {
          description = "Installs a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak install flathub";
          body = "${pkgs.flatpak}/bin/flatpak install flathub \"$argv\"";
        };

        flatkill = {
          description = "Kills a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak kill";
          body = "${pkgs.flatpak}/bin/flatpak kill \"$argv\"";
        };

        flatlist = {
          description = "Searches for an installed flatpak";
          body = "${pkgs.flatpak}/bin/flatpak list \"$argv\"";
        };

        flatrem = {
          description = "Uninstalls a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak uninstall";
          body = "${pkgs.flatpak}/bin/flatpak uninstall \"$argv\"";
        };

        flatrun = {
          description = "Runs a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak run";
          body = "${pkgs.flatpak}/bin/flatpak run \"$argv\"";
        };

        flatsear = {
          description = "Searches for a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak search";
          body = "${pkgs.flatpak}/bin/flatpak search \"$argv\"";
        };

        flatup = {
          description = "Update flatpaks";
          wraps = "${pkgs.flatpak}/bin/flatpak update";
          body = "${pkgs.flatpak}/bin/flatpak update \"$argv\"";
        };

        packMgr = {
          description = "Package manager for NixOS and Flatpak";
          body = ''
            set -g homeFlake /etc/nixos/home-manager/tomm
            set -g systemFlake /etc/nixos/system-config

            function fzfSelect
                command printf "%s\n" "$argv" | command ${pkgs.fzf}/bin/fzf \
                    --preview "" \
                    --tmux right,30
            end

            function nixOS
                if test "$argv[2]" = Rebuild
                    command ${pkgs.nh}/bin/nh os switch --ask "$systemFlake" --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = "Rebuild and upgrade"
                    command ${pkgs.nh}/bin/nh os switch --ask --update "$systemFlake" --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Search
                    commandline "${pkgs.nh}/bin/nh search "
                    return 0
                end

                if test "$argv[2]" = Clean
                    command ${pkgs.nh}/bin/nh clean
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Cancel
                    return 0
                end

                set -l list Rebuild "Rebuild and upgrade" Search Clean Cancel
                set -l selection (fzfSelect "$list")
                packMgr "$argv" "$selection"
            end

            function homeManager
                if test "$argv[2]" = Rebuild
                    command ${pkgs.nh}/bin/nh home switch --ask "$homeFlake" --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = "Rebuild and upgrade"
                    command ${pkgs.nh}/bin/nh home switch --ask --update "$homeFlake" --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Cancel
                    return 0
                end

                set -l list Rebuild "Rebuild and upgrade" Cancel
                set -l selection (fzfSelect "$list")
                packMgr "$argv" "$selection"
            end

            function flatpak
                if test "$argv[2]" = Update
                    flatup
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Install
                    commandline "flatins "
                    return 0
                end

                if test "$argv[2]" = Clean
                    # This one in particular needs to be done like this,
                    # because the other way wouldn't let me press enter
                    commandline flatclean
                    and commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Count
                    flatcount
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = "Count apps"
                    flatcountapp
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = "Count runtimes"
                    flatcountrun
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = "Package information"
                    commandline "flatinfo "
                    return 0
                end

                if test "$argv[2]" = Kill
                    commandline "flatkill "
                    return 0
                end

                if test "$argv[2]" = List
                    flatlist
                    commandline -f execute
                    return 0
                end

                if test "$argv[2]" = Uninstall
                    commandline "flatrem "
                    return 0
                end

                if test "$argv[2]" = Run
                    commandline "flatrun "
                    return 0
                end

                if test "$argv[2]" = Search
                    commandline "flatsear "
                    return 0
                end

                if test "$argv[2]" = Cancel
                    return 0
                end

                set -l list \
                    Update \
                    Install \
                    Clean \
                    Count \
                    "Count apps" \
                    "Count runtimes" \
                    "Package information" \
                    Kill \
                    List \
                    Uninstall \
                    Run \
                    Search \
                    Cancel
                set -l selection (fzfSelect "$list")
                packMgr "$argv" "$selection"
            end

            if test "$argv[1]" = NixOS
            	nixOS "$argv"
            	return 0
            end

            if test "$argv[1]" = Home-Manager
            	homeManager "$argv"
            	return 0
            end

            if test "$argv[1]" = Flatpak
            	flatpak "$argv"
            	return 0
            end

            if test "$argv[1]" = Cancel
            	return 0
            end

            set -l initialList NixOS Home-Manager Flatpak Cancel
            set -l selection (fzfSelect "$initialList")
            packMgr "$selection"
          '';
        };
      }
      // (
        if config.programs.yazi.enable
        then {
          yazi = {
            description = "Open yazi and change directory";
            body = ''
              set tmp (mktemp -t "yazi-cwd.XXXXXX")
              ${pkgs.yazi}/bin/yazi "$argv" --cwd-file="$tmp"
              if read -z cwd <"$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
              	cd -- "$cwd"
              end
              rm -f -- "$tmp"
            '';
          };
        }
        else {}
      );

    completions = {
      asciiValue.body = "complete -c asciiValue -f";

      checkArgs.body = ''
        function checkArgsComplete
            set -l tokens (commandline -xpc)
            set -l cmd "$tokens[2]"

            if test -n "$cmd"
                complete -C "$cmd "(commandline -ct)
            end
        end

        complete -c checkArgs -a '(checkArgsComplete)'
      '';
    };

    shellAliases = {
      "cat" = "${pkgs.bat}/bin/bat --paging=never";
      "less" = "${pkgs.bat}/bin/bat --paging=always";
      "ls" = "${pkgs.eza}/bin/eza --git --icons=always --long --all --group --header --links --color=always --no-quotes --smart-group --group-directories-first --time-style='+%H:%m %d/%m/%y'";
      "man" = "${pkgs.bat-extras.batman}/bin/batman";
    };

    plugins = let
      fishPlugin = name: {
        inherit name;
        inherit (pkgs.fishPlugins.${name}) src;
      };
    in [
      (fishPlugin "done")
      (fishPlugin "autopair")
      (fishPlugin "tide")
    ];
  };
}
