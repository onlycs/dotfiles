{ lib, ... }:
let
  h = import ./utils.nix { inherit lib; };
  variables = import ./variables.nix;

  floatClasses = [
    (h.escRegex "org.gnome.FileRoller")
    "file-roller"
    "blueman-manager"
    (h.escRegex "com.github.GradienceTeam.Gradience")
    "system-config-printer"
    (h.escRegex "org.quickshell")
    (h.escRegex "org.gnome.Settings")
    (h.escRegex "org.pulseaudio.pavucontrol")
    (h.escRegex "com.saivert.pwvucontrol")
    (h.escRegex "org.gnome.Calculator")
  ];

  resizeClasses = [
    (h.escRegex "org.gnome.Settings")
    (h.escRegex "org.pulseaudio.pavucontrol")
    (h.escRegex "com.saivert.pwvucontrol")
    (h.escRegex "org.gnome.Loupe")
    "bitwarden"
  ];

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
    configFile.kwinrc.Windows.Placement = "Centered";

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
