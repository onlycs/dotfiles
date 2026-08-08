{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  colors = import ../../colors { inherit pkgs lib; };
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];
  programs.zen-browser.enable = true;

  # Declaratively manage CSS files for Zen Browser
  # This will apply to all Zen Browser profiles
  home.file = {
    ".zen/gr175hdc.Default Profile/chrome/userContent.css" = {
      source = colors.zen.userContent;
      force = true;
    };
    ".zen/gr175hdc.Default Profile/chrome/userChrome.css" = {
      source = colors.zen.userChrome;
      force = true;
    };
  };
}
