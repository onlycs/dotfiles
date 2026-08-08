{ pkgs, lib, ... }:
let
  colors = import ../../colors { inherit pkgs lib; };
in
{
  services.wayle = {
    enable = true;
    settings = import ./wayle.nix;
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
