{pkgs, ...}: {
  programs.tmux = {
    enable = true;
    extraConfig = ''
      # Settings
      set -g base-index 1
      setw -g pane-base-index 1
      setw -g display-panes-time 2000
      set -g mouse on
      set -g renumber-windows on
      set -g set-titles on
      set -g default-terminal "tmux-256color"
      set -sg terminal-overrides ",*:RGB"
      set -g mode-keys vi
      set -g status-keys vi
      set -g status-interval 1
      set -g clock-mode-style 24
      set -g escape-time 0
      set -g focus-events on
      set -g status-position top
      set -g allow-passthrough on
      set -g visual-activity off
      set -ga update-environment TERM
      set -ga update-environment TERM_PROGRAM

      # Keybinds
      set -g prefix C-s
      unbind t
      unbind x
      unbind c
      unbind \[
      bind-key -T root C-M-y copy-mode
      bind-key -T root C-M-s kill-pane
      bind-key -T root C-M-w new-window
      bind-key -T root C-M-h previous-window
      bind-key -T root C-M-l next-window
      bind-key -T root C-M-n run-shell "tmux new-session -d"
      bind-key -T root C-M-f run-shell "${
        let
          script = pkgs.writeShellScript "startSessionizer.bash" ''
            SELECTED=$(${pkgs.fd}/bin/fd . ${./sessions} | sed 's/.json//' | \
            	${pkgs.fzf}/bin/fzf --delimiter / --with-nth -1 --preview "" \
            	--tmux right,25% --keep-right \
            )

            file="$SELECTED".json
            if [[ -z "$file" ]]; then
            	exit
            fi

            sessionName=$(${pkgs.jq}/bin/jq -r '.name' "$file")
            if [[ "$sessionName" == "null" ]]; then
            	exit
            fi

            if ! tmux has-session -t "$sessionName" 2>/dev/null; then
            	path=$(${pkgs.jq}/bin/jq -r '.path' "$file" | ${pkgs.gettext}/bin/envsubst)
            	if [[ "$path" == "null" ]]; then
            		path="$HOME"
            	fi

            	if [[ $(${pkgs.jq}/bin/jq '(.windows // []) | length' "$file") -eq 0 ]]; then
            		tmux new-session -d -s "$sessionName" -c "$path"
            	else
            		firstTime=true
            		while IFS= read -r window; do
            			windowName=$(${pkgs.jq}/bin/jq -r '.name' <<< "$window")
            			windowCommand=$(${pkgs.jq}/bin/jq -r '.command' <<< "$window")

            			if [[ "$firstTime" = true ]]; then
            				firstWindowName="$windowName"
            			fi

            			if [[ "$firstTime" = true ]]; then
            				tmux new-session -d -s "$sessionName" -n "$windowName" -c "$path"
            				firstTime=false
            			else
            				tmux new-window -t "$sessionName" -n "$windowName" -c "$path"
            			fi

            			if [[ "$windowCommand" != "null" ]]; then
            				tmux send-keys -t "$sessionName":"$windowName" "$windowCommand" C-m
            			fi

            		done < <(${pkgs.jq}/bin/jq -c '.windows[]' "$file")

            		tmux select-window -t "$sessionName":"$firstWindowName"
            	fi
            fi
            tmux switch-client -t "$sessionName"
          '';
        in "bash ${script}"
      }"
    '';
  };
}
