{ lib, ... }:
let
  h = import ./utils.nix { inherit lib; };
  variables = import ./variables.nix;

  # Hyprland's float rules, with the GNOME apps swapped for their KDE
  # replacements (file-roller -> Ark, gnome-calculator -> KCalc,
  # GNOME Settings -> System Settings, Loupe -> Gwenview). The audio mixers
  # and blueman are Plasma applets/settings pages now, not windows.
  floatWindowClasses = [
    "org.kde.ark"
    "com.github.GradienceTeam.Gradience"
    "system-config-printer"
    "org.quickshell"
    "systemsettings"
    "org.kde.kcalc"
  ];

  resizeWindowClasses = [
    "systemsettings"
    "org.kde.gwenview"
    "bitwarden"
  ];

  floatClasses = map h.escRegex floatWindowClasses;
  resizeClasses = map h.escRegex resizeWindowClasses;
  resizeClass = h.regexconcat resizeClasses;

  resizeTitle = h.regexconcat [
    "Select( a)? File(s)?"
    "Open( a)? File(s)?"
    "File (Operation|Upload)( Progress)?"
    "Export Image as PNG"
    "GIMP Crash Debug"
    "Save As"
    "Library"
    "Extension.*Bitwarden"
  ];

  resizeThunderbird = h.regexconcat [
    "Write:.*"
    "Edit .*"
    "New Event:.*"
  ];

  resizeRule = description: match: {
    inherit description match;
    apply.size = {
      value = variables.resizeTo;
      apply = "initially";
    };
  };
in
{
  programs.plasma = {
    configFile.kwinrc = {
      Windows.Placement = "Centered";

      # kwindle. Reloaded on `qdbus org.kde.KWin /KWin reconfigure`.
      Kwindle = {
        GapsIn = variables.gapsIn;
        GapsOut = variables.gapsOut;
        # Same float rules as the Hyprland config (anchored regexes).
        FloatClasses = "^(${
          h.regexconcat (
            map h.escRegex [
              "krunner"
              "yakuake"
              "kded"
            ]
            ++ [ "polkit.*" ]
            ++ floatClasses
            ++ resizeClasses
          )
        })$";
        FloatTitles = "^(${resizeTitle})$";
        # Matched against "<class> <title>".
        FloatWindows = "^thunderbird (${resizeThunderbird})$";
      };
    };

    # configFile.kwinrc."Script-polonium" = {
    #   RawRegex = true;
    #   IgnoreWindowClasses = "krunner, yakuake, kded, polkit, plasmashell, xwaylandvideobridge";
    #   UntileWindowClasses = h.csv (floatClasses ++ resizeClasses);
    #   UntileWindowCaptions = h.csv [
    #     resizeTitle
    #     resizeThunderbird
    #   ];
    # };

    window-rules = [
      (resizeRule "1024x768 utility apps" {
        window-class = {
          value = resizeClass;
          type = "regex";
          match-whole = false;
        };
      })
      (resizeRule "1024x768 dialogs" {
        title = {
          value = resizeTitle;
          type = "regex";
        };
      })
      (resizeRule "1024x768 Thunderbird compose/event windows" {
        window-class = {
          value = "thunderbird";
          type = "exact";
        };
        title = {
          value = resizeThunderbird;
          type = "regex";
        };
      })
    ];
  };
}
