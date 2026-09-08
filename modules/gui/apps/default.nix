{
  pkgs,
  inputs,
  ...
}:
{
  home.packages = with pkgs; [
    # Video games
    prismlauncher
    gamemode
    mangohud

    # Communication
    slack
    signal-desktop
    thunderbird-bin
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Media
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
    kdePackages.partitionmanager
    gpu-screen-recorder
    gpu-screen-recorder-gtk

    # File management
    kdePackages.kio-extras

    # Code
    android-studio
    jetbrains.idea
    vscode
    (google-antigravity.override { useFHS = false; })
    claude-code
    codex
    godot
    winboat

    # Internet
    qbittorrent
  ];
}
