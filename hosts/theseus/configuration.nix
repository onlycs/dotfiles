{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/secrets.nix
    ../../modules/cli/ssh
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "theseus";
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";

    ethernet.macAddress = "preserve";
    wifi.macAddress = "random";

    ensureProfiles = {
      environmentFiles = [ config.sops.secrets.wghome-env.path ];
      profiles.wghome = {
        connection = {
          id = "wghome";
          type = "wireguard";
          interface-name = "wghome";
          autoconnect = false;
        };

        wireguard.private-key = "$WGHOME_PRIVATE_KEY";

        "wireguard-peer.$WGHOME_PUBLIC_KEY" = {
          preshared-key = "$WGHOME_PSK";
          preshared-key-flags = 0;

          endpoint = "$WGHOME_ENDPOINT";
          allowed-ips = "0.0.0.0/0";
          persistent-keepalive = 25;
        };

        ipv4 = {
          method = "manual";
          address1 = "$WGHOME_ADDRESS";
          dns = "10.43.53.53";
          dns-search = "~cluster.local,~home";
        };

        ipv6.method = "disabled";
      };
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

  services.usbmuxd.enable = true;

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

  # Enable fingerprint support
  services.fprintd.enable = true;

  # Enable the X11 windowing system
  services.xserver.enable = false;

  # KDE Plasma with Hyprland-style dwindle tiling (kwindle, github:onlycs/vibe-kwindle)
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  programs.kwindle.enable = true;
  programs.partition-manager.enable = true;
  # Thunderbird handles mail and calendars; keep only the Akonadi base that
  # the clock widget's PIM Events reads.
  programs.kde-pim = {
    kmail = false;
    kontact = false;
    merkuro = false;
  };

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

    # Plasma adds xdg-desktop-portal-kde; GTK stays as a fallback.
    extraPortals = with pkgs; [ xdg-desktop-portal-gtk ];

    config.common.default = [
      "kde"
      "gtk"
    ];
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

    wireplumber.extraConfig."10-bluez-sink" = {
      "monitor.bluez.properties" = {
        "bluez5.roles" = [
          "a2dp_sink"
          "a2dp_source"
          "hsp_hs"
          "hsp_ag"
          "hfp_hf"
          "hfp_ag"
        ];

        "bluez5.codecs" = [
          "sbc"
          "sbc_xq"
          "aac"
          "ldac"
        ];

        # Optional: force 990/909 kbps LDAC
        "bluez5.a2dp.ldac.quality" = "hq";
      };
    };
  };

  # Enable fingerprint authentication for sudo and other services
  security.pam.services.gdm-password.fprintAuth = true;
  security.pam.services.sudo.fprintAuth = true;
  # security.pam.services.enableGnomeKeyring = true;

  # Power
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Flatpak
  services.flatpak.enable = true;
  programs.nix-ld.enable = true;

  programs.dconf.enable = true;
  services.udev.packages = with pkgs; [ picotool ];
  services.accounts-daemon.enable = true;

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
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    daemon.settings = {
      dns = [ "1.1.1.1" ];
    };
  };
  systemd.services.boot-kick =
    let
      lazyUnits = [
        "docker.service"
      ];
    in
    {
      description = "Start Docker in the background";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl start --no-block ${lib.concatStringsSep " " lazyUnits}";
      };
    };

  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;

  # Remote access
  services.openssh.enable = true;

  # System packages
  environment.systemPackages = with pkgs; [
    # System Settings > Login Screen (SDDM).
    kdePackages.sddm-kcm
    # Digital Clock calendar: "PIM Events" plugin. It only reads Akonadi, so
    # the CalDAV calendars Thunderbird uses are also added there (one-time,
    # via akonadiconsole) purely to feed the widget.
    kdePackages.kdepim-addons
    kdePackages.akonadiconsole
    # Akonadi's calendar serializer; without it plasmashell can't read the
    # events ("Item N has no payload") and the widget stays empty.
    kdePackages.akonadi-calendar

    bitwarden-desktop
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default
    glib
    libmtp

    # Keys
    sops
    sequoia-sq
    sequoia-chameleon-gnupg
  ];

  environment.shells = with pkgs; [
    bashInteractive
    zsh
    nushell
  ];

  services.lsfg-vk = {
    enable = true;
    ui.enable = true;
  };
  # services.solaar.enable = true;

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
      ibm-plex
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;

      defaultFonts = {
        monospace = [
          "JetBrainsMono Nerd Font"
        ];
      };
    };
  };

  system.stateVersion = "25.11";
}
