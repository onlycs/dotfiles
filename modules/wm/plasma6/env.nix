{ ... }:
{
  home.sessionVariables = {
    # Toolkit backends
    GDK_BACKEND = "wayland,x11";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland,x11";
    CLUTTER_BACKEND = "wayland";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";

    # Misc
    STEAM_FORCE_DESKTOPUI_SCALING = "1.25";
    _JAVA_AWT_WM_NONREPARENTING = "1";
  };
}
