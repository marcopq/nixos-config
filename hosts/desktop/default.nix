# Desktop PC: i5-13400F + RTX 4060, Intel Wi-Fi. NixOS on the Crucial 240 GB SATA SSD (provisional).
{
  config,
  lib,
  inputs,
  ...
}:

let
  provisional =
    config.disko.devices.disk.main.device == "/dev/disk/by-id/ata-CT240BX500SSD1_1911E178BDA5";
in
{
  imports = [
    inputs.disko.nixosModules.disko
    ./disko.nix
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/cachyos.nix
    ../../modules/nvidia.nix
    ../../modules/plasma.nix
    ../../modules/gaming.nix
    ../../modules/ssh.nix
  ];

  # Do not touch the firmware boot order while Bazzite is still the default OS:
  # systemd-boot is installed to the fallback path EFI/BOOT/BOOTX64.EFI of this disk,
  # pick it from the motherboard boot menu. Switch to true once NixOS is the main system.
  boot.loader.efi.canTouchEfiVariables = false;

  # Passwordless sudo only while NixOS lives on the provisional Crucial 240 GB SSD, so rebuilds
  # can run unattended over SSH. It is tied to disko's target disk (not to a comment): pointing
  # disko.nix at the final disk re-enables the sudo password automatically.
  security.sudo.wheelNeedsPassword = !provisional;
  warnings = lib.optional provisional "desktop: provisional install on the 240 GB SSD, sudo does not ask for a password (see hosts/desktop/default.nix).";

  # Monthly integrity check of all btrfs filesystems (fstrim is already on by default).
  services.btrfs.autoScrub.enable = true;

  # Intel CNVi Bluetooth (same card as the Wi-Fi). Plasma picks it up via bluedevil.
  hardware.bluetooth.enable = true;

  # Existing data disks (btrfs, whole volume). Never formatted by this config.
  # nofail + short timeout: a missing/failed disk must not block boot.
  fileSystems =
    let
      dataDisk = uuid: {
        device = "/dev/disk/by-uuid/${uuid}";
        fsType = "btrfs";
        options = [
          "compress=zstd:1"
          "noatime"
          "nofail"
          "x-systemd.device-timeout=10s"
        ];
      };
    in
    {
      "/mnt/Almacen" = dataDisk "2355ce43-568a-4d4a-b56b-fa7acc005d25"; # sda1, WD 1 TB HDD
      "/mnt/Extra" = dataDisk "e1fb76ac-1a48-498c-a4a1-45f1fe765cb6"; # nvme1n1p3, Crucial P3 2 TB
    };

  users.users.marco.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIZneHxM401z15C2mHN6mPgS3TNejz3o6/xEXkiwfH68 macbook"
  ];

  # Set once at install time; never change it afterwards.
  system.stateVersion = "27.05";
}
