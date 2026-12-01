{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # System info
    fastfetch

    # Archives
    zip
    xz
    unzip
    p7zip

    # Utils
    ripgrep
    fd
    fzf

    # Networking tools
    dnsutils
    aria2
    inetutils
    wget

    # Misc
    cmatrix
    which
    tree
    gnused
    gnutar
    gawk
    zstd
    system-config-printer
    cups

    # System call monitoring
    strace
    ltrace
    lsof

    # System tools
    sysstat
    lm_sensors
    ethtool
    pciutils
    usbutils
    killall
    htop
    vim

    # Programming
    python3
    virtualenv
    uv
    ollama-vulkan
    libnotify
    qmk
    qmk-udev-rules
    kubectl
    kubernetes-helm
    argocd
    android-tools
    forgejo-cli
    github-cli

    # framework
    framework-tool
    framework-tool-tui
    fw-ectool

    sbctl

    graphviz
  ];
}
