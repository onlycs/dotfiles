# Every bind from modules/wm/hyprland/binds.nix, mapped onto Plasma.
#
# Not listed here because Plasma already does them: brightness, volume,
# mute and media keys (powerdevil / plasma-pa / MPRIS), Super+L lock.
{ lib, pkgs, ... }:
let
  h = import ./utils.nix { inherit lib; };
  scripts = import ./scripts.nix { inherit pkgs; };

  commands = {
    # Apps
    terminal = h.hotkey "Kitty" "Meta+T" "kitty";
    browser = h.hotkey "Zen" "Meta+F" "zen-beta";
    # Was `wayle panel settings`; wayle is a Hyprland bar, so Plasma's settings.
    settings = h.hotkey "System Settings" "Meta+I" "systemsettings";

    # Utilities
    studentId = h.hotkey "Copy student ID" "Meta+U" ''bash -c "printf 122885103 | wl-copy"'';
    colorPicker = h.hotkey "Color picker" "Meta+C" "${scripts.colorPicker}";
    ocr = h.hotkey "OCR region" "Meta+Print" "${scripts.ocr}";
    screenshot = h.hotkey "Screenshot region" "Print" "${scripts.screenshot}";
  };
in
{
  programs.plasma = {
    hotkeys.commands = commands;

    shortcuts = {
      kwin = {
        "Window On All Desktops" = "Meta+P"; # pin (pinned windows always float)
        "Window Fullscreen" = "Meta+G";
        "Window Close" = "Meta+Q";
        "KwindleToggleFloat" = "Meta+W"; # kwindle

        # Defaults that collide with the binds above.
        Overview = [ ]; # Meta+W
        "Grid View" = [ ]; # Meta+G
        "Edit Tiles" = [ ]; # Meta+T
        Cube = [ ];
      }
      // h.desktopShortcuts "Switch to Desktop" "Meta"
      // h.desktopShortcuts "Window to Desktop" "Meta+Alt"; # doesn't follow, like follow = false

      plasmashell = h.taskManagerEntries // {
        "activate application launcher" = "Alt+F1"; # free up Meta for KRunner
        "manage activities" = [ ]; # Meta+Q
        "show-on-mouse-pos" = "Meta+V"; # Klipper clipboard history (was vicinae)
      };

      # Tapping Super alone opens KRunner, like vicinae on the SUPER_L release bind.
      "org.kde.krunner.desktop"._launch = [
        "Meta"
        "Alt+Space"
      ];

      ksmserver."Lock Session" = [
        "Meta+L"
        "Screensaver"
      ];

      "org.kde.dolphin.desktop"._launch = "Meta+E"; # was nautilus
      "org.kde.plasma-systemmonitor.desktop"._launch = "Ctrl+Shift+Esc"; # was missioncenter
      "org.kde.plasma.emojier.desktop"._launch = "Meta+."; # was vicinae emoji search
      "org.kde.kscreen.desktop".ShowOSD = [ ]; # Meta+P
      "org.kde.spectacle.desktop" = {
        _launch = [ ]; # Print
        ActiveWindowScreenShot = [ ]; # Meta+Print
      };
    };

    # Super+LMB / Super+RMB belong to kwindle (Hyprland-style
    # drag-to-retile and split resizing), so KWin's own versions are off.
    configFile.kwinrc.MouseBindings = {
      CommandAllKey = "Meta";
      CommandAll1 = "Nothing";
      CommandAll3 = "Nothing";
    };
  };
}
