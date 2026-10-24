{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  speedpt = temp: speed: {
    temp = temp;
    speed = speed;
  };

  fs = svol: {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvol=${svol}"
      "compress=zstd"
      "noatime"
    ];
  };
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.systemd.enable = true;
  boot.initrd.luks.devices."cryptroot" = {
    device = "/dev/disk/by-label/cryptfs";
    allowDiscards = true;
    crypttabExtraOpts = [
      "tpm2-device=auto"
      "tpm2-pcrs=0+2+7"
      "tpm2-with-pin=yes"
    ];
  };
  boot.initrd.kernelModules = [
    "aesni_intel"
  ];
  boot.kernelModules = [
    "kvm-amd"
    "v4l2loopback"
  ];
  boot.extraModulePackages = with config.boot.kernelPackages; [
    (v4l2loopback.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        find $out/lib/modules -maxdepth 2 -type f -name 'modules.*' -delete
      '';
    }))
  ];
  boot.extraModprobeConfig = ''
    options parport_pc io=0x378 irq=7 dma=1
    options v4l2loopback devices=1 video_nr=10 card_label="VirtualCam" exclusive_caps=1
  '';
  boot.kernelParams = [ "mt7921e.disable_aspm=1" ];
  boot.kernelPackages = pkgs.linuxPackages_latest.extend (
    kfinal: kprev: {
      framework-laptop-kmod = kprev.framework-laptop-kmod.overrideAttrs (old: {
        makeFlags = old.makeFlags ++ [
          "INSTALL_MOD_PATH=${placeholder "out"}"
          "INSTALL_MOD_DIR=extra"
          "DEPMOD=true"
        ];
        installPhase = null; # fall back to stdenv's default: make ... modules_install
        installTargets = [ "modules_install" ];
      });
    }
  );

  fileSystems."/" = fs "@";
  fileSystems."/home" = fs "@home";
  fileSystems."/nix" = fs "@nix";
  fileSystems."/.snapshots" = fs "@snapshots";

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/bootfs";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-label/swapfs"; }
  ];

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.wlp1s0.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  hardware.fw-fanctrl = {
    enable = true;
    config = {
      strategies = {
        silent = {
          fanSpeedUpdateFrequency = 5;
          movingAverageInterval = 40;
          speedCurve = [
            (speedpt 0 15)
            (speedpt 40 15)
            (speedpt 60 30)
            (speedpt 70 50)
            (speedpt 75 50)
            (speedpt 85 50)
          ];
        };
        agile = {
          fanSpeedUpdateFrequency = 3;
          movingAverageInterval = 15;
          speedCurve = [
            (speedpt 0 15)
            (speedpt 40 15)
            (speedpt 60 30)
            (speedpt 70 40)
            (speedpt 75 80)
            (speedpt 85 100)
          ];
        };
      };
      defaultStrategy = "agile";
    };
  };
}
