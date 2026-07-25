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
        palette = {
          bg = "#11111b";
          blue = "#74c7ec";
          elevated = "#1e1e2e";
          fg = "#cdd6f4";
          fg-muted = "#bac2de";
          green = "#a6e3a1";
          primary = "#b4befe";
          red = "#f38ba8";
          surface = "#181825";
          yellow = "#f9e2af";
        };
        scale = 1.15;
        theme-provider = "matugen";
      };
    };
  };

  home.file = {
    ".local/share/vicinae/themes/matugen.toml" = {
      source = colors.vicinae;
      force = true;
    };
    ".config/vicinae/home.json" = {
      source = ./vicinae.jsonc;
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

  home.packages = with pkgs; [
    matugen
  ];
}
