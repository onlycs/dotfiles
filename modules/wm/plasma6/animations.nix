{ ... }:
let
  variables = import ./variables.nix;
in
{
  programs.plasma = {
    kwin.effects = {
      windowOpenClose.animation = "glide";
      desktopSwitching.animation = "slide";
    };

    configFile.kwinrc.KDE.AnimationDurationFactor = variables.animationDurationFactor;
  };
}
