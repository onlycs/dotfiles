{ ... }:
let
  variables = import ./variables.nix;
in
{
  programs.plasma = {
    kwin.effects = {
      # Window open/close/move animations come from vibe-kwindle's
      # dwindleanim effect (Hyprland beziers, hardcoded).
      windowOpenClose.animation = "off";
      desktopSwitching.animation = "slide";
    };

    # vibe-kwindle un-maximizes tiled windows; don't animate that twice.
    configFile.kwinrc.Plugins.maximizeEnabled = false;

    configFile.kwinrc.KDE.AnimationDurationFactor = variables.animationDurationFactor;
  };
}
