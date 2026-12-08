{ pkgs, ... }:
let
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.jinja2 ]);
  wallpaper = ../../assets/wallpaper.jpg;
  colors = pkgs.runCommand "colors.json" { nativeBuildInputs = [ pkgs.matugen ]; } ''
    HOME=$TMPDIR matugen image ${wallpaper} --json hex --mode dark --quiet --source-color-index 0 > $out
  '';

  theme =
    template:
    pkgs.runCommand (baseNameOf (toString template)) { nativeBuildInputs = [ pythonEnv ]; } ''
      python3 ${./processor.py} ${colors} ${template} ${wallpaper} $out
    '';

  jsonRaw = (builtins.fromJSON (builtins.unsafeDiscardStringContext (builtins.readFile colors)));
  flatten =
    x:
    if builtins.isAttrs x then
      if (builtins.attrNames x) == [ "color" ] && builtins.isString x.color then
        x.color
      else
        builtins.mapAttrs (_: flatten) x
    else
      x;

  json = flatten jsonRaw;
in
{
  pallette = json.colors;
  json = colors;
  wallpaper = wallpaper;
  gtk3 = theme ./gtk3.css;
  gtk4 = theme ./gtk4.css;
  hyprland = theme ./hyprland.lua;
  vicinae = theme ./vicinae.toml;
  librewolf = {
    userChrome = theme ./librewolf-userChrome.css;
    userContent = theme ./librewolf-userContent.css;
  };
  gtklock = theme ./gtklock.css;
}
