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
    inputs.qbz.packages.${pkgs.system}.default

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
    android-studio
    jetbrains.idea
    vscode
    (google-antigravity.override { useFHS = false; })
    claude-code
    inputs.nixos-chatgpt.packages.${system}.default
    godot
    winboat

    # Internet
    qbittorrent
    networkmanagerapplet

    # FRC
    choreo
    elastic-dashboard

    freelens-bin
    lens

    (pkgs.symlinkJoin {
      name = "aptakube-x11";
      paths = [ pkgs.aptakube ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/aptakube \
          --set GDK_BACKEND x11
      '';
    })
  ];
}
