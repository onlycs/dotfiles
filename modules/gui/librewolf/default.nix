{ pkgs, config, ... }:
let
  colors = import ../../colors { inherit pkgs; };
in
{
  programs.librewolf = {
    enable = true;

    # LibreWolf now keeps its data in $XDG_CONFIG_HOME/librewolf/librewolf
    # (home-manager defaults to ~/.librewolf); this also pins the wrapper to it.
    configPath = "${config.xdg.configHome}/librewolf/librewolf";

    profiles.default = {
      id = 0;
      isDefault = true;
      path = "nul696n8.default"; # the existing profile, so nothing is lost

      userChrome = colors.librewolf.userChrome;
      userContent = colors.librewolf.userContent;

      settings = {
        # Zen-ish layout: native vertical tabs in the revamped sidebar
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.visibility" = "always-show";
        "browser.toolbars.bookmarks.visibility" = "never";

        # Follow the system (Plasma) dark theme
        "layout.css.prefers-color-scheme.content-override" = 0;
        "ui.systemUsesDarkTheme" = 1;
      };
    };
  };
}
