{ pkgs, ... }:
{
  # Open Bitwarden on login.
  xdg.configFile."autostart/bitwarden.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Bitwarden
    Exec=${pkgs.bitwarden-desktop}/bin/bitwarden
    OnlyShowIn=KDE;
    X-KDE-autostart-phase=2
  '';

  # Delete trash older than 30 days.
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
