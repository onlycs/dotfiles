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
    gnome-contacts
    thunderbird-bin
    inputs.helium.packages.${system}.default

    # Media
    pavucontrol
    mpv
    crosspipe
    pwvucontrol
    loupe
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
    gnome-calculator

    # System utilities
    mission-center
    gnome-disk-utility
    gnome-text-editor
    gnome-control-center
    gpu-screen-recorder
    gpu-screen-recorder-gtk
    # gcr

    # File management
    nautilus
    nautilus-open-any-terminal
    sushi

    # code
    jetbrains.idea
    claude-code
    winboat
    opencode
    opencode-desktop
    opencode-claude-auth

    # Internet
    qbittorrent
    networkmanagerapplet

    # FRC
    choreo
    elastic-dashboard

    winbox
  ];
}
