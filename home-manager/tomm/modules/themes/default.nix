{
  pkgs,
  config,
  lib,
  ...
}: let
  polarity = "Dark";
in {
  imports = [./catppuccin.nix];

  gtk = {
    enable = true;
    font = {
      name = "Inter";
      size = 11.0;
      package = pkgs.inter;
    };
    colorScheme = lib.toLower polarity;
    gtk4.theme = config.gtk.theme;
  };

  home = {
    pointerCursor = {
      enable = true;
      gtk.enable = true;
      hyprcursor.enable = true;
      sway.enable = true;
      x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 20;
    };

    activation.link-fonts = lib.hm.dag.entryAfter ["writeBoundary"] ''
      fontLocation=${config.xdg.dataHome}/fonts
      if [ ! -e "$fontLocation" ]; then
      	run ln -sf /run/current-system/sw/share/X11/fonts "$fontLocation"
      fi
    '';

    sessionVariables = let
      monitor = builtins.elemAt (builtins.filter (m: m.default) config.monitors) 0;
      inherit (monitor) scale;
    in {
      GTK_THEME = config.gtk.theme.name;
      ICON_THEME = config.gtk.iconTheme.name;
      HYPRCURSOR_THEME = config.home.pointerCursor.name;
      HYPRCURSOR_SIZE = 20;
      KRITA_NO_STYLE_OVERRIDE = 1;
      GDK_SCALE = scale;
      QT_AUTO_SCREEN_SCALE_FACTOR = 1;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";
    kvantum.enable = true;
    qt6ctSettings = {
      Appearance = {
        style = "kvantum";
        icon_theme = "Papirus-${polarity}";
        standar_dialogs = "xdgdesktopportal";
      };
      Fonts = {
        general = "\"${config.gtk.font.name},${toString (builtins.floor config.gtk.font.size)}\"";
        fixed = "\"${config.gtk.font.name},${toString (builtins.floor config.gtk.font.size)}\"";
      };
    };
    qt5ctSettings = config.qt.qt6ctSettings;
  };

  wayland.windowManager.hyprland.settings.plugin.hyprfocus.bar_text_font = config.gtk.font.name;
}
