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
      function createKeybind
          set -l keybind $argv[1]
          set -l command $argv[2]

          for mode in (bind --list-modes)
              bind -M $mode $keybind $command
          end
      end

      set -l prefix "commandline -f kill-whole-line;"
      createKeybind \cf "$prefix $FILE_MANAGER"
      createKeybind \ce "$prefix $EDITOR ."
      createKeybind \cp "$prefix packMgr"
      createKeybind \cg "$prefix ${pkgs.lazygit}/bin/lazygit"
      createKeybind \co "$prefix ${pkgs.opencode}/bin/opencode"
      createKeybind \ea "fish_commandline_prepend checkArgs"

      # Done Plugin
      set -a __done_exclude '^pgrep'

      ${
        if config.programs.tmux.enable
        then ''
          # Tmux
          set tmuxSession Default
          if ! tmux has-session -t $tmuxSession 2>/dev/null
              tmux new-session -d -s $tmuxSession
          end
          tmux attach-session -t $tmuxSession 2>/dev/null
        ''
        else "# Tmux is disabled"
      }
    '';

    # TODO: add when possible
    # binds = let
    #   prefix = "commandline -f kill-whole-line;";
    # in {
    #   fileManager = {
    #     name = "ctrl-f";
    #     command = "${prefix} $FILE_MANAGER";
    #   };
    #   editor = {
    #     name = "ctrl-e";
    #     command = "${prefix} $EDITOR";
    #   };
    #   packMgr = {
    #     name = "ctrl-p";
    #     command = "${prefix} packMgr";
    #   };
    #   lazygit = {
    #     name = "ctrl-g";
    #     command = "${prefix} ${pkgs.lazygit}/bin/lazygit";
    #   };
    #   opencode = {
    #     name = "ctrl-o";
    #     command = "${prefix} ${pkgs.opencode}/bin/opencode";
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
            if test (count $argv) -lt 1
                echo "Expected an argument"
                return 1
            end

            if test (string length $argv[1]) -gt 1
                echo "Warning: only considering the first character"
            end

            printf '%d\n' $argv[1]
          '';
        };

        arduino-eject = {
          description = "Compile and upload arduino file into Arduino and open the serial monitor";
          body = ''
            set file $argv[1]
            set usb $argv[2]
            set fqbn $argv[3]

            arduino-cli compile --fqbn $fqbn $file
            and arduino-cli upload -p $usb --fqbn $fqbn $file
            and arduino-cli monitor -p $usb --fqbn $fqbn
          '';
        };

        checkArgs = {
          description = "Check how arguments expand";
          body = "echo $argv";
        };

        flatclean = {
          description = "Removes orphaned flatpaks";
          wraps = "${pkgs.flatpak}/bin/flatpak uninstall --unused";
          body = "${pkgs.flatpak}/bin/flatpak uninstall --unused";
        };

        flatcountapp = {
          description = "Counts how many flatpak apps there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '(${pkgs.flatpak}/bin/flatpak list --app | count)' flatpak applications\n' $argv";
        };

        flatcount = {
          description = "Counts how many flatpaks there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '$(${pkgs.flatpak}/bin/flatpak list | count)' flatpaks\n' $argv";
        };

        flatcountrun = {
          description = "Counts how many flatpak runtimes there are";
          body = "printf '\n\\033[36;1m[󰋼 INFO]\\033[0m You have '$(${pkgs.flatpak}/bin/flatpak list --runtime | count)' flatpak runtimes\n' $argv";
        };

        flatinfo = {
          description = "Prints info about a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak info";
          body = "${pkgs.flatpak}/bin/flatpak info $argv";
        };

        flatins = {
          description = "Installs a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak install flathub";
          body = "${pkgs.flatpak}/bin/flatpak install flathub $argv";
        };

        flatkill = {
          description = "Kills a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak kill";
          body = "${pkgs.flatpak}/bin/flatpak kill $argv";
        };

        flatlist = {
          description = "Searches for an installed flatpak";
          body = "${pkgs.flatpak}/bin/flatpak list $argv";
        };

        flatrem = {
          description = "Uninstalls a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak uninstall";
          body = "${pkgs.flatpak}/bin/flatpak uninstall $argv";
        };

        flatrun = {
          description = "Runs a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak run";
          body = "${pkgs.flatpak}/bin/flatpak run $argv";
        };

        flatsear = {
          description = "Searches for a flatpak";
          wraps = "${pkgs.flatpak}/bin/flatpak search";
          body = "${pkgs.flatpak}/bin/flatpak search $argv";
        };

        flatup = {
          description = "Update flatpaks";
          wraps = "${pkgs.flatpak}/bin/flatpak update";
          body = "${pkgs.flatpak}/bin/flatpak update $argv";
        };

        packMgr = {
          description = "Package manager for NixOS and Flatpak";
          body = ''
            set -g homeFlake /etc/nixos/home-manager/tomm
            set -g systemFlake /etc/nixos/system-config

            function fzfSelect
                printf "%s\n" $argv | ${pkgs.fzf}/bin/fzf \
                    --preview "" \
                    --tmux right,30
            end

            function nixOS
                set -l list Rebuild "Rebuild and upgrade" Search Clean Cancel
                set -l selection (fzfSelect $list)
                if test -z "$selection"
                    return 1
                end

                if test $selection = Rebuild
                    ${pkgs.nh}/bin/nh os switch --ask $systemFlake --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test $selection = "Rebuild and upgrade"
                    ${pkgs.nh}/bin/nh os switch --ask --update $systemFlake --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test $selection = Search
                    commandline -r "${pkgs.nh}/bin/nh search "
                    return 0
                end

                if test $selection = Clean
                    ${pkgs.nh}/bin/nh clean all
                    commandline -f execute
                    return 0
                end

                if test $selection = Cancel
                    return 0
                end
            end

            function homeManager
                set -l list Rebuild "Rebuild and upgrade" CLean Cancel
                set -l selection (fzfSelect $list)
                if test -z "$selection"
                    return 1
                end

                if test $selection = Rebuild
                    ${pkgs.nh}/bin/nh home switch --ask $homeFlake --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test $selection = "Rebuild and upgrade"
                    ${pkgs.nh}/bin/nh home switch --ask --update $homeFlake --show-activation-logs
                    commandline -f execute
                    return 0
                end

                if test $selection = Clean
                    ${pkgs.nh}/bin/nh clean user
                    commandline -f execute
                    return 0
                end

                if test $selection = Cancel
                    return 0
                end
            end

            function flatpak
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
                set -l selection (fzfSelect $list)
                if test -z "$selection"
                    return 1
                end

                if test $selection = Update
                    flatup
                    commandline -f execute
                    return 0
                end

                if test $selection = Install
                    commandline -r "flatins "
                    return 0
                end

                if test $selection = Clean
                    commandline -f flatclean
                    return 0
                end

                if test $selection = Count
                    flatcount
                    commandline -f execute
                    return 0
                end

                if test $selection = "Count apps"
                    flatcountapp
                    commandline -f execute
                    return 0
                end

                if test $selection = "Count runtimes"
                    flatcountrun
                    commandline -f execute
                    return 0
                end

                if test $selection = "Package information"
                    commandline -r "flatinfo "
                    return 0
                end

                if test $selection = Kill
                    commandline -r "flatkill "
                    return 0
                end

                if test $selection = List
                    flatlist
                    commandline -f execute
                    return 0
                end

                if test $selection = Uninstall
                    commandline -r "flatrem "
                    return 0
                end

                if test $selection = Run
                    commandline -r "flatrun "
                    return 0
                end

                if test $selection = Search
                    commandline -r "flatsear "
                    return 0
                end

                if test $selection = Cancel
                    return 0
                end
            end

            set -l initialList NixOS Home-Manager Flatpak Cancel
            set -l selection (fzfSelect $initialList)
            if test -z "$selection"
                return 1
            end

            if test $selection = NixOS
            	  nixOS
                return $status
            end

            if test $selection = Home-Manager
            	  homeManager
                return $status
            end

            if test $selection = Flatpak
            	  flatpak
                return $status
            end

            if test $selection = Cancel
                return 0
            end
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
              ${pkgs.yazi}/bin/yazi $argv --cwd-file=$tmp
              if read -z cwd <$tmp; and [ -n $cwd ]; and [ $cwd != $PWD ]
                  cd -- $cwd
              end
              rm -f -- $tmp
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
            set -l cmd $tokens[2]

            if test -n $cmd
                complete -C $cmd (commandline -ct)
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
