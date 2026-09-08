{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  wghome = fromTOML (builtins.readFile /home/angad/.dotfiles/assets/wghome.conf);
  nmdel = it: "${builtins.replaceStrings [ ", " "," ] [ ";" ";" ] it};";
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use stable kernel (for NVIDIA driver compatibility)
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "theseus";
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";

    ethernet.macAddress = "preserve";
    wifi.macAddress = "random";

    ensureProfiles.profiles.wghome = {
      connection = {
        id = "wghome";
        type = "wireguard";
        interface-name = "wghome";
        autoconnect = false;
      };

      wireguard = {
        private-key = wghome.Interface.PrivateKey;
      };

      "wireguard-peer.${wghome.Peer.PublicKey}" = {
        preshared-key = wghome.Peer.PresharedKey;
        preshared-key-flags = 0;
        endpoint = wghome.Peer.Endpoint;
        allowed-ips = nmdel wghome.Peer.AllowedIPs;
        persistent-keepalive = wghome.Peer.PersistentKeepalive;
      };

      ipv4 = {
        method = "manual";
        address1 = wghome.Interface.Address;
        dns = nmdel wghome.Interface.DNS;
      };

      ipv6.method = "disabled";
    };
  };

  networking.firewall.enable = false;
  services.resolved = {
    enable = true;
    settings.Resolve.Domains = [ "fios-router.home" ];
  };
  networking.resolvconf.enable = false;
  systemd.services.NetworkManager-wait-online.enable = false;
  services.automatic-timezoned.enable = true;

  # Time zone
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable hardware graphics acceleration
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-tools
      vulkan-headers
      vulkan-validation-layers
      mesa

      libva
      libva-vdpau-driver
      libva-utils

      libvdpau-va-gl
    ];
    enable32Bit = true;
  };

  hardware.flipperzero.enable = true;

  # Enable bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
      };
    };
  };
  hardware.xpadneo.enable = true;
  hardware.steam-hardware.enable = true;
  services.blueman.enable = true;

  # Enable fingerprint support
  services.fprintd.enable = true;

  # Enable the X11 windowing system
  services.xserver.enable = false;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;

  # Firmware updates
  services.fwupd.enable = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-qt;
  };

  # Enable CUPS to print documents
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      brlaser
      gutenprint
      gutenprintBin
    ];
  };

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland
    ];

    config = {
      common.default = [ "gtk" ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
    };
  };

  # Enable sound with pipewire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };
  services.pipewire.wireplumber.extraConfig."10-bluez-sink" = {
    "monitor.bluez.properties" = {
      "bluez5.roles" = [
        "a2dp_sink"
        "a2dp_source"
        "hsp_hs"
        "hsp_ag"
        "hfp_hf"
        "hfp_ag"
      ];
    };
  };

  # Enable fingerprint authentication for sudo and other services
  security.pam.services.gdm-password.fprintAuth = true;
  security.pam.services.sudo.fprintAuth = true;

  # Power
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Flatpak
  services.flatpak.enable = true;
  programs.nix-ld.enable = true;

  # Gnome etc
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gnome-settings-daemon.enable = true;
  services.gnome.gnome-online-accounts.enable = true;
  services.gnome.evolution-data-server.enable = true;
  programs.seahorse.enable = true;
  programs.dconf.enable = true;
  services.gvfs.enable = true;
  services.udev.packages = with pkgs; [ gnome-settings-daemon ];
  services.accounts-daemon.enable = true;

  programs.codexDesktopLinux.enable = true;

  # Enable Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    package = pkgs.steam.override {
      steam-unwrapped = pkgs.steam-unwrapped.overrideAttrs (old: {
        postFixup = ''
          ${old.postFixup or ""}
          for f in "$out"/share/applications/*.desktop; do
            sed -i 's/^Name=Steam$/Name=Steam (Native)/' "$f"
          done
        '';
      });
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
    "electron-40.10.5"
  ];

  nix = {
    settings = {
      # Enable Flake Feature
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Parallel downloads
      http-connections = 128;

      # Parallel builds
      max-jobs = "auto";
      cores = 0;

      # Keep build outputs for faster rebuilds
      keep-outputs = true;
      keep-derivations = true;

      substituters = [
        "https://hyprland.cachix.org"
        "https://vicinae.cachix.org"
        "https://lanzaboote.cachix.org"
      ];
      trusted-public-keys = [
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
        "lanzaboote.cachix.org-1:Nt9//zGmqkg1k5iu+B3bkj3OmHKjSw9pvf3faffLLNk="
      ];
    };
  };

  services.fast-nix-gc = {
    enable = true;
    automatic = true;
    dates = "weekly";
    deleteOlderThan = "30d";
    keepRecent = "1d";
  };

  services.fast-nix-optimise = {
    enable = true;
    automatic = true;
    dates = "weekly";
  };

  # Enable Docker
  virtualisation.docker.enable = true;
  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;

  # Local multimodal inference for the Workada review agent.
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    host = "127.0.0.1";
    port = 11434;
    loadModels = [ "qwen3-vl:8b-instruct-q4_K_M" ];
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_IGPU_ENABLE = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_CONTEXT_LENGTH = "32768";
      OLLAMA_KEEP_ALIVE = "20m";
      GGML_VK_VISIBLE_DEVICES = "0";
    };
  };

  # Remote access
  services.openssh.enable = true;

  # System packages
  environment.systemPackages = with pkgs; [
    polkit_gnome
    bitwarden-desktop
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  environment.shells = with pkgs; [
    bashInteractive
    zsh
  ];

  services.lsfg-vk = {
    enable = true;
    ui.enable = true;
  };
  # programs.solaar.enable = true;

  services.ratbagd.enable = true;
  services.logind = {
    settings = {
      Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked = "ignore";
        IdleAction = "suspend";
        IdleActionSec = "15min";
      };
    };
  };

  security.wrappers.gsr-kms-server = {
    owner = "root";
    group = "root";
    capabilities = "cap_sys_admin+ep";
    source = "${pkgs.gpu-screen-recorder}/bin/gsr-kms-server";
  };

  security.polkit.enable = true;

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      inter
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;

      defaultFonts = {
        # sansSerif = [
        #   "Inter Display"
        #   "Noto Sans"
        #   "Noto Sans CJK SC"
        # ];

        # serif = [
        #   "Noto Serif"
        #   "Noto Serif CJK SC"
        # ];

        monospace = [
          "JetBrainsMono Nerd Font"
        ];

        # emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  system.stateVersion = "25.11";
}
