# Desktop: Intel CPU, systemd-boot, single ext4 disk.
{ hostName, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = hostName;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Never change this after install; it is not a package-set version.
  system.stateVersion = "26.05";
}
