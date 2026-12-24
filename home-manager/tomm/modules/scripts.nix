{
  pkgs,
  config,
  ...
}: {
  xdg.dataFile."scripts/albumart.bash" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash

      ##########################################################################
      # https://github.com/VishnuSanal/dotfiles/blob/main/bin/mpd-album-art.sh #
      ##########################################################################

      THUMB="/tmp/mpdAlbumArt.jpg"

      while true; do
      	if [ $(${pkgs.mpc}/bin/mpc status %state%) == "playing" ]; then
      		FILE="${config.xdg.userDirs.music}/$(${pkgs.mpc}/bin/mpc current -f %file%)"
      	fi
      	echo "$FILE"
      	${pkgs.ffmpeg-full}/bin/ffmpeg -i "$FILE" "$THUMB" -y &> /dev/null
      	${pkgs.mpc}/bin/mpc idle player
      done
    '';
  };

  home.file = {
    ".local/bin/wallpaper-change" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash
        set -euo pipefail

        wallpapersDir="${config.xdg.userDirs.pictures}/Wallpapers"
        cacheDir="${config.xdg.cacheHome}"
        wallpaperNum="$cacheDir/wallpaperNum"
        mkdir -p "$wallpapersDir"
        touch "$wallpaperNum"

        wallpapers=()
        while IFS= read -r -d ''' file; do
        	wallpapers+=("$file")
        done < <(find "$wallpapersDir" -maxdepth 1 -type f \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) -print0 | sort -z)
        wallpaperCount="''${#wallpapers[@]}"
        if [ "$wallpaperCount" -eq 0 ]; then
        	echo "No wallpapers found in $wallpapersDir." >&2
        	exit 1
        fi
        selected=$(cat "$wallpaperNum" 2>/dev/null || echo "1")

        getNewIndex() {
        	local arg="''${1:-}"
        	if [[ "$arg" =~ ^[0-9]+$ ]] && [ "$arg" -ge 1 ] && [ "$arg" -le "$wallpaperCount" ]; then
        		printf "\033[0;32m[MODE]\033[0m Direct\n" >&2
        		echo "$arg"
        	elif [[ "$arg" == "startup" ]]; then
        		printf "\033[0;32m[MODE]\033[0m Startup\n" >&2
        		echo "$selected"
        	elif [[ "$arg" == "random" ]]; then
        		local randomNum=$(("$RANDOM" % "$wallpaperCount" + 1))
        		printf "\033[0;32m[MODE]\033[0m Random\n" >&2
        		echo "$randomNum"
        	else
        		local next=$((selected + 1))
        		if [[ next -gt wallpaperCount ]]; then
        			next=1
        		fi
        		printf "\033[0;32m[MODE]\033[0m Cycle\n" >&2
        		echo "$next"
        	fi
        }
        new=$(getNewIndex "''${1:-}")
        wallpaper="''${wallpapers[$((new-1))]}"
        ln -sf "$wallpaper" "$cacheDir/wallpaper"

        case "''${XDG_SESSION_TYPE:-}" in
        	wayland)
        		if pgrep awww-daemon &>/dev/null; then
        			printf "\033[0;32m[INFO]\033[0m Selecting wallpaper %s\n" "$wallpaper"
        			${pkgs.awww}/bin/awww img "$wallpaper" --transition-step 150 --transition-type wipe --transition-bezier .33,1,.67,1
        		else
        			echo "Error: awww-daemon is not initialized" >&2
        			exit 1
        		fi
        		;;
        	*)
        		printf "\033[0;32m[INFO]\033[0m Selecting wallpaper %s\n" "$wallpaper"
        		${pkgs.feh}/bin/feh --bg-fill "$wallpaper"
        esac

        echo "$new" > "$wallpaperNum"
      '';
    };

    ".local/bin/backupSystem" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash
        set -euo pipefail

        backupDir="${config.home.homeDirectory}/Backup"
        list="$backupDir/toBackup.txt"
        current="$backupDir/currentBackup.tar.zst"
        last="$backupDir/lastBackup.tar.zst"
        tmp="$backupDir/.new.tar.zst"

        # Creating paths and ignoring non-existent ones
        paths=()
        while IFS= read -r p || [[ -n "$p" ]]; do
          [[ -z "$p" || "$p" == \#* ]] && continue
          [[ "$p" == /* ]] || { echo "Path not absolute: $p" >&2; exit 1; }
          if sudo test -e "$p" || sudo test -L "$p"; then
            paths+=("''${p#/}")
          fi
        done < "$list"

        (( ''${#paths[@]} )) || { echo "Empty list" >&2; exit 1; }

        # Getting parent directories (to handle ownership later)
        mapfile -t parents < <(
          for p in "''${paths[@]}"; do
            while p=$(dirname "$p"); [[ "$p" != . ]]; do
              echo "$p"
            done
          done | sort -u
        )

        trap 'rm -f "$tmp"' EXIT

        # Compressing files and handling ownership
        rc=0
        sudo tar --zstd -cf "$tmp" -C / \
          --no-recursion "''${parents[@]}" \
          --recursion "''${paths[@]}" || rc=$?
        (( rc <= 1 )) || exit "$rc"

        sudo chown --reference="$backupDir" "$tmp"
        mode=$(stat -c %a "$backupDir")
        sudo chmod "$(printf '%o' $(( 8#$mode & 8#666 )))" "$tmp"

        tar --zstd -tf "$tmp" > /dev/null

        # Moving old backup (unless asked otherwise)
        if [[ "''${1:-}" != "--dontMove" && -f "$current" ]]; then
          mv -f "$current" "$last"
        fi
        # Saving backup
        mv -f "$tmp" "$current"

        echo "Backup complete"
      '';
    };

    ".local/bin/backupImages" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash
        set -euo pipefail

        backupPath="$HOME/Downloads"
        old="$backupPath/old"
        new="$backupPath/new"
        mkdir -p "$new"

        renameFile() {
          file="$1"
          ext="''${file##*.}"
          ext="''${ext,,}"
          datetime=$(date -r "$file" "+%Y-%m-%d_%H-%M-%S")
          dest="$new/''${datetime}.''${ext}"
          if [[ -e "$dest" ]]; then
            i=1
            while [[ -e "''${dest%.*}_$i.''${ext}" ]]; do ((i++)); done
            dest="''${dest%.*}_$i.''${ext}"
          fi
          mv -- "$file" "$dest"
        }

        convertImage() {
          ext="''${1##*.}"
          ext="''${ext,,}"
          case "$ext" in
            heic|jpg|jpeg|png|webp)
              ${pkgs.imagemagick}/bin/magick "$1" -auto-orient "''${1%.*}.jpeg" &&
            [ "$ext" != "jpeg" ] &&
            rm -- "$1"
              ;;
          esac
        }

        convertVideo() {
          ext="''${1##*.}"
          ext="''${ext,,}"
          case "$ext" in
            mov)
              ${pkgs.ffmpeg-full}/bin/ffmpeg -i "$1" -c:v libx264 -c:a aac "''${1%.*}.mp4" && rm -- "$1"
              ;;
          esac
        }

        export -f renameFile convertImage convertVideo
        export new

        printf "Copying images/videos...\n"
        cp -pru "$old"/* "$new" && printf "Done\n" || printf "An error occurred"
        printf "Renaming...\n"
        find "$new" -type f -print0 | ${pkgs.parallel}/bin/parallel -0 -j32 renameFile {} && printf "Done\n" || printf "An error occurred"
        printf "Converting images...\n"
        find "$new" -type f -print0 | ${pkgs.parallel}/bin/parallel -0 -j16 convertImage {} && printf "Done\n" || printf "An error occurred"
        printf "Converting videos...\n"
        find "$new" -type f ! -iname "*.mp4" -print0 | ${pkgs.parallel}/bin/parallel -0 -j2 convertVideo {} && printf "Done\n" || printf "An error occurred"
      '';
    };

    ".local/bin/backupToDest" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash

        if [ $# -ne 1 ]; then
        	exit 1
        fi

        backupDest="$1"

        sudo rm -rI "$backupDest"
        sudo ${pkgs.rsync}/bin/rsync -aHAX --update ${config.home.homeDirectory}/Backup/*.tar.zst "$backupDest/" &
        wait
      '';
    };
  };
}
