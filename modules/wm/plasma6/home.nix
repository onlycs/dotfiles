{ pkgs, ... }:
let
  variables = import ./variables.nix;
  colors = import ../../colors { inherit pkgs; };
in
{
  imports = [
    ./animations.nix
    ./binds.nix
    ./decoration.nix
    ./env.nix
    ./execs.nix
    ./input.nix
    ./rules.nix
  ];

  home.packages = with pkgs; [
    wl-clipboard
    bibata-cursors
    tesseract
    brightnessctl
    trash-cli
    kdePackages.spectacle
  ];

  # Launcher, clipboard history and emoji picker (same as on Hyprland).
  programs.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true;
    };
  };

  home.file = {
    ".local/share/vicinae/themes/matugen.toml" = {
      source = colors.vicinae;
      force = true;
    };
    ".config/vicinae/home.json" = {
      source = ../shell/vicinae.jsonc;
      force = true;
    };
  };

  # Forward bluetooth media buttons to MPRIS.
  services.mpris-proxy.enable = true;

  programs.plasma = {
    enable = true;

    workspace.cursor = {
      theme = variables.cursorTheme;
      size = variables.cursorSize;
    };

    kwin = {
      edgeBarrier = 0;
      cornerBarrier = false;

      virtualDesktops = {
        number = 10;
        rows = 1;
      };
    };

    configFile.kwinrc = {
      # kwindle (github:onlycs/vibe-kwindle), installed by programs.kwindle in
      # hosts/theseus/configuration.nix.
      Plugins = {
        kwindleEnabled = true;
        kwindleanimEnabled = true;
      };

      # Hyprland input:follow_mouse = 1: focus follows the cursor, no raise.
      Windows = {
        FocusPolicy = "FocusFollowsMouse";
        NextFocusPrefersMouse = true;
        AutoRaise = false;
        DelayFocusInterval = 0;
      };

      Compositing.AllowTearing = false;
      Wayland.EnablePrimarySelection = false; # misc:middle_click_paste = false
    };

    kscreenlocker = {
      autoLock = true;
      lockOnResume = true;
      timeout = 5;
      passwordRequired = true;
      lockOnStartup = false;
    };

    # Same timings as hypridle: lock at 5 min, screen off at 5.5 min.
    powerdevil =
      let
        screenOff = {
          idleTimeout = 330;
          idleTimeoutWhenLocked = 30;
        };
      in
      {
        AC.turnOffDisplay = screenOff;
        battery.turnOffDisplay = screenOff;
        lowBattery.turnOffDisplay = screenOff;
      };
  };
}
