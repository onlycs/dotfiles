{ pkgs, ... }: {
  programs.gtklock = {
    enable = true;
    modules = with pkgs; [
      gtklock-powerbar-module
      gtklock-userinfo-module
    ];
    config = {
      main = {
        gtk-theme = "Adwaita-dark";
        time-format = "%l:%M %p";
      };
    };
  };
}
