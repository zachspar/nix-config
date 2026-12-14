# UEFI Secure Boot via Lanzaboote. Import from a host configuration.nix.
# Replaces systemd-boot from base.nix. Do not import together with bios-uefi.nix.
#
# Keys stay on the host in /var/lib/sbctl (mode 600, not in this repo). The
# first switch signs the ESP, so create them before that switch:
#
#   nix shell nixpkgs#sbctl
#   sudo sbctl create-keys
#   sudo nixos-rebuild switch --flake /etc/nixos#<hostname>
#   sudo sbctl verify
#
# Then put the firmware in Secure Boot Setup Mode. Do not clear the
# forbidden-signature (dbx) database. Boot back into NixOS and enroll,
# keeping Microsoft keys so vendor firmware updates still verify:
#
#   sudo sbctl enroll-keys --microsoft
#
# Reboot. `bootctl status` should report Secure Boot enabled (user).
# https://nix-community.github.io/lanzaboote/
{ inputs, lib, pkgs, ... }:

{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  environment.systemPackages = [ pkgs.sbctl ];

  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
}
