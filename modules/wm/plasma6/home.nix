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

    # configFile.kwinrc."Script-polonium" = {
    #   RebuildDelay = 10;
    #   TileResizeAmount = 10;
    #   DefaultEngine = 0;
    #   BTreeInsertionStyle = 1;
    #   BTreeInsertInActive = true;
    #   BTreeSwapInsertSide = false;
    #   BTreeRotateLayout = false;
    #   Borders = 4;
    #   TiledWindowsBelow = true;
    #   WindowDragPolicy = 1;
    #   DragRetilePoint = 0;
    #   TilePopups = false;
    # };

    kwin.scripts.polonium = {
      enable = true;

      settings = {
        borderVisibility = "borderAll";

        layout = {
          engine = "binaryTree";
          insertionPoint = "activeWindow";
          rotate = false;
        };

        maximizeSingleWindow = false;
        tilePopups = false;
        saveOnTileEdit = true;
      };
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
