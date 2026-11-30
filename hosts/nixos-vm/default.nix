# Test VM (virt-manager, QEMU/KVM). Everything insecure-but-convenient lives here only.
{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/cachyos.nix
    ../../modules/plasma.nix
    ../../modules/gaming.nix
    ../../modules/ssh.nix
  ];

  # QEMU/KVM + SPICE guest integration (system daemon + user session agent for auto-resize & clipboard)
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
  environment.systemPackages = [ pkgs.spice-vdagent ];

  # Convenient passwordless sudo for VM iteration only
  security.sudo.wheelNeedsPassword = false;

  users.users.marco = {
    initialPassword = "nixos";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAsKLHkcnqb7DSCWhPvpizo7iVxZ2HfxkYXt697foLHZ nixos-vm"
    ];
  };

  # Set once at install time; never change it afterwards.
  system.stateVersion = "27.05";
}
