# What modules/wm/hyprland/execs.nix starts that Plasma doesn't already.
# (Plasma has its own polkit agent, keyring and clipboard history;
# mpris-proxy is a systemd unit in home.nix.)
#
# Bitwarden isn't here: its own "start automatically on login" setting writes
# ~/.config/autostart/bitwarden.desktop, and managing that path from Nix too
# makes home-manager refuse to activate.
{ pkgs, ... }:
{
  # trash-empty 30 on login, and daily after that.
  systemd.user.services.trash-empty = {
    Unit.Description = "Delete trash older than 30 days";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.trash-cli}/bin/trash-empty 30";
    };
  };

  systemd.user.timers.trash-empty = {
    Unit.Description = "Periodically empty old trash";
    Timer = {
      OnStartupSec = "2m";
      OnUnitActiveSec = "1d";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
