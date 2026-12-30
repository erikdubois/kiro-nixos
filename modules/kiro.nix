# The whole Kiro-NixOS desktop in one module: both Kiro sessions, the Kiro apps and dotfiles, and Kiro's system layer.
# The live ISO uses it, and so does every installed system: the installer's /etc/nixos/flake.nix imports it.
{ lib, ... }:
{
  imports = [
    ./ohmychadwm.nix
    ./kiro-xfce.nix
    ./kiro-apps.nix
    ./kiro-dot-files.nix
    ./kiro-system.nix
    ./kiro-user-packages.nix
  ];

  programs.ohmychadwm.enable = lib.mkDefault true;
  programs.kiro-xfce.enable = lib.mkDefault true;
  kiro.system.enable = lib.mkDefault true;
  services.displayManager.defaultSession = lib.mkDefault "ohmychadwm";

  # The installed system is a flake (/etc/nixos/flake.nix), so nixos-rebuild needs flakes.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Shown in the boot menu, /etc/os-release and the installer; the distro ID stays "nixos".
  system.nixos.distroName = "Kiro-NixOS";
}
