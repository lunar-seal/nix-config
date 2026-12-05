{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../modules/hardware/ddcci.nix
    ../modules/hardware/dt990-audio.nix
  ];

  networking.hostName = "moonshield";

  # Allow SSH over the local Ethernet LAN as well as WireGuard.
  services.openssh.reachableOn = [
    "enp6s0"
    "wg1"
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usbhid"
    "sd_mod"
  ];
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback.out ];
  boot.kernelModules = [
    "kvm-amd"
    "v4l2loopback"
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "nodev";
  boot.loader.grub.efiSupport = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  # Live systemd job tree on tty12 during boot and shutdown.
  services.bootvine.enable = true;

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/5f6d8a0b-5541-460b-a832-8360763f28bb";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/7257-59F7";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 32768;
    }
  ];

  # Compressed swap in RAM ahead of /swapfile (zram gets the higher priority), e.g. for AOSP's soong analysis.
  zramSwap = {
    enable = true;
    memoryPercent = 200;
    algorithm = "zstd";
  };

  hardware.enableRedistributableFirmware = true;
}
