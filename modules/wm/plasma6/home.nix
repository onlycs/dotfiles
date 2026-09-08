{
  pkgs,
  ...
}:
let
  variables = import ./variables.nix;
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

    kdePackages.dolphin
    kdePackages.spectacle
    kdePackages.plasma-systemmonitor
    kdePackages.kwalletmanager
    kdePackages.krohnkite
  ];

  programs.plasma = {
    enable = true;

    workspace = {
      cursor = {
        theme = variables.cursorTheme;
        size = variables.cursorSize;
      };
    };

    kwin = {
      edgeBarrier = 0;
      cornerBarrier = false;

      virtualDesktops = {
        number = 10;
        rows = 1;
      };

      tiling.padding = variables.gaps;
    };

    configFile.kwinrc = {
      Plugins.krohnkiteEnabled = true;
    };

    kscreenlocker = {
      autoLock = true;
      lockOnResume = true;
      timeout = 5;
      passwordRequired = true;
      lockOnStartup = false;
    };

    powerdevil = {
      AC.turnOffDisplay = {
        idleTimeout = 330;
        idleTimeoutWhenLocked = 30;
      };
      battery.turnOffDisplay = {
        idleTimeout = 330;
        idleTimeoutWhenLocked = 30;
      };
      lowBattery.turnOffDisplay = {
        idleTimeout = 330;
        idleTimeoutWhenLocked = 30;
      };
    };

    configFile.kwinrc = {
      Compositing.AllowTearing = false;
      Wayland.EnablePrimarySelection = false;
    };
  };
}
