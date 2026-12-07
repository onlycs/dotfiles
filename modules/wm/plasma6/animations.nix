{ ... }:
let
  variables = import ./variables.nix;
in
{
  programs.plasma = {
    kwin.effects = {
      # Window open/close/move animations come from kwindle's
      # kwindleanim effect (Hyprland beziers, hardcoded).
      windowOpenClose.animation = "off";
      desktopSwitching.animation = "slide";
    };

    # kwindle un-maximizes tiled windows; don't animate that twice.
    configFile.kwinrc.Plugins.maximizeEnabled = false;

    configFile.kwinrc.KDE.AnimationDurationFactor = variables.animationDurationFactor;
  };
}
