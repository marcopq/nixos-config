# Hardware of the desktop (i5-13400F, Intel 700-series chipset, NVMe + SATA, Intel CNVi Wi-Fi).
# Written in advance from the hardware seen in Bazzite, in the same shape as
# `nixos-generate-config --no-filesystems`. During install, compare it with
#   nixos-generate-config --no-filesystems --root /mnt --show-hardware-config
# and replace it if it differs. File systems come from ./disko.nix.
{ config, lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
