{ pkgs, inputs, ... }:
let
  colors = import ../../colors { inherit pkgs; };
in
{
  programs.gtklock = {
    enable = true;
    style = builtins.readFile colors.gtklock;
    modules = with pkgs; [
      gtklock-powerbar-module
      gtklock-userinfo-module
      inputs.gtklock-plugin-parallel-auth.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    config = {
      main = {
        gtk-theme = "Adwaita-dark";
        time-format = "%-l:%M %p";
        layout = toString ./gtklock.xml;
      };
      userinfo = {
        under-clock = true;
      };
    };
  };

  security.pam.services.gtklock.fprintAuth = false;
}
