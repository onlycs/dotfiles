{ pkgs, ... }:
let
  colors = import ../../colors { inherit pkgs; };
in
{
  programs.plasma.kwin.effects.blur = {
    enable = true;
    strength = 8;
    noiseStrength = 1;
  };

  programs.plasma.workspace = {
    colorScheme = "BreezeDark";
    theme = "breeze-dark";
    wallpaper = colors.wallpaper;
  };
}
