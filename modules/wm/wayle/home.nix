{ pkgs, lib, ... }:
let
  colors = import ../../colors { inherit pkgs lib; };
in
{
  services.wayle = {
    enable = true;

    settings = {
      bar = {
        layout = [
          {
            center = [ "window-title" ];
            left = [ "hyprland-workspaces" ];
            monitor = "*";
            right = [
              {
                modules = [
                  "media"
                  "cava"
                ];
                name = "media";
              }
              "bluetooth"
              "network"
              "battery"
              {
                modules = [
                  "clock"
                  "world-clock"
                ];
                name = "datetime";
              }
              "dashboard"
              "notifications"
            ];
            show = true;
          }
        ];
        inset-edge = 0.35;
        inset-ends = 0.35;
        padding-ends = 0.35;
        module-gap = 0.35;
        background-opacity = 85;
        rounding = "sm";
      };
      wallpaper = {
        engine-enabled = false;
      };
      modules = {
        bluetooth = {
          label-show = false;
        };
        cava = {
          bars = 10;
          left-click = "dropdown:media";
        };
        clock = {
          format = "%l:%M %p";
        };
        media = {
          label-max-length = 24;
        };
        network = {
          label-show = false;
        };
        notifications = {
          label-show = false;
        };
        world-clock = {
          icon-show = false;
        };
      };
      styling = {
        scale = 1;
        theme-provider = "matugen";
      };
    };
  };

  home.file = {
    ".local/share/vicinae/themes/matugen.toml" = {
      source = colors.vicinae;
      force = true;
    };
    ".cache/wayle/matugen-colors.json" = {
      source = colors.json;
      force = true;
    };
    ".config/vicinae/home.json" = {
      source = ./vicinae.jsonc;
      force = true;
    };
    "Pictures/Wallpapers/wallpaper.jpg" = {
      source = colors.wallpaper;
      force = true;
    };
  };

  programs.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true;
    };
  };

  home.packages = with pkgs; [ matugen ];
}
