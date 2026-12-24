# TEMPLATE, not used by the build. The real hardware config is not committed because it is specific to
# one machine (disk UUIDs, drivers, CPU). configuration.nix imports it from
# /etc/nixos/hardware-configuration.nix.
#
# The NixOS installer normally writes that file for you. If it is missing, either
#   - generate it:  sudo nixos-generate-config
#   - or copy this file there and fill in every <...>
{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  # Drivers needed to reach the root disk at boot, e.g. "nvme" "xhci_pci" "usb_storage" "sd_mod"
  boot.initrd.availableKernelModules = [ ];
  # Virtualisation: "kvm-amd" or "kvm-intel"
  boot.kernelModules = [ ];

  # Partition UUIDs: lsblk -f
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/<root-uuid>";
    fsType = "ext4";
  };

  # EFI system partition
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/<boot-uuid>";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  # On Intel: hardware.cpu.intel.updateMicrocode
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
