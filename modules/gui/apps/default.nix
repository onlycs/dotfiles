{
  pkgs,
  inputs,
  ...
}:
{
  home.packages = with pkgs; [
    # video games
    prismlauncher
    gamemode
    mangohud

    # Communication
    slack
    signal-desktop
    thunderbird-bin
    inputs.helium.packages.${system}.default

    # Media (image viewer: Gwenview; audio mixer: Plasma's applet)
    mpv
    crosspipe
    ffmpeg
    wf-recorder
    # inputs.qbz.packages.${pkgs.system}.default

    # Graphics & Design
    gimp
    inkscape
    kdePackages.kdenlive
    obs-studio

    # Productivity
    libreoffice
    obsidian
    kdePackages.kcalc

    # System utilities
    # (System Monitor, Kate and System Settings come with Plasma;
    # Partition Manager is programs.partition-manager in the host config)
    gpu-screen-recorder
    gpu-screen-recorder-gtk
    # gcr

    # code
    jetbrains.idea
    claude-code
    winboat
    opencode
    opencode-desktop
    opencode-claude-auth
    kwi

    # Internet
    qbittorrent

    # FRC
    choreo
    elastic-dashboard

    winbox
  ];
}
