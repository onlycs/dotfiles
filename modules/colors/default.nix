{ pkgs, ... }:
let
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.jinja2 ]);
  colors = pkgs.runCommand "colors.json" { nativeBuildInputs = [ pkgs.matugen ]; } ''
    HOME=$TMPDIR matugen image ${./wallpaper.jpg} --json hex --mode dark --quiet --source-color-index 0 > $out
  '';

  theme =
    template:
    pkgs.runCommand (baseNameOf (toString template)) { nativeBuildInputs = [ pythonEnv ]; } ''
      python3 ${./processor.py} ${colors} ${template} $out
    '';
in
{
  json = colors;
  gtk3 = theme ./gtk3.css;
  gtk4 = theme ./gtk4.css;
  hyprland = theme ./hyprland.lua;
  vicinae = theme ./vicinae.toml;
  zen = {
    userChrome = theme ./zen-userChrome.css;
    userContent = theme ./zen-userContent.css;
  };
}
