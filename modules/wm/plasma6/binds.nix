{ lib, ... }:
let
  h = import ./utils.nix { inherit lib; };

  commands = {
    terminal = h.hotkey "Kitty" "Meta+T" "kitty";
    browser = h.hotkey "Zen" "Meta+F" "zen-beta";
    #studentId = h.hotkey "Copy student ID" "Meta+U" ''
    #  printf 122885103 | wl-copy
    #'';
  };
in
{
  programs.plasma = {
    shortcuts = {
      kwin = {
        "Window On All Desktops" = "Meta+P";
        "Window Fullscreen" = "Meta+G";
        "Window Close" = "Meta+Q";
        "KrohnkiteToggleFloat" = "Meta+W";
        "KrohnkiteSpiralLayout" = "Meta+Shift+S";

        Overview = [ ];
        "Grid View" = [ ];
        "Edit Tiles" = [ ];
        Cube = [ ];
      }
      // h.desktopShortcuts "Switch to Desktop" "Meta"
      // h.desktopShortcuts "Window to Desktop" "Meta+Alt";

      plasmashell = h.taskManagerEntries // {
        "manage activities" = [ ];
        "show-on-mouse-pos" = "Meta+V";
      };

      # Native KDE applications/actions, but on your existing keys.
      "org.kde.dolphin.desktop"._launch = "Meta+E";
      "org.kde.plasma-systemmonitor.desktop"._launch = "Ctrl+Shift+Escape";
      "org.kde.plasma.emojier.desktop"._launch = "Meta+.";

      # Plasma normally wants Meta+P for the display chooser.
      "org.kde.kscreen.desktop".ShowOSD = [ ];
    };

    hotkeys.commands = commands;

    configFile.kwinrc.MouseBindings = {
      CommandAllKey = "Meta";
      CommandAll1 = "Move";
      CommandAll3 = "Resize";
    };
  };
}
