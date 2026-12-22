# Kiro's user dotfiles: alacritty (opacity 0.8, Hack Nerd Font Mono), fastfetch, btop, GTK/Qt settings, ~/.bin,
# the bash, zsh and fish configs, and Variety's settings.
# modules/kiro-skel.nix copies them into each home at the first X login.
{ lib, pkgs, ... }:
let
  kiro-dot-files = pkgs.callPackage ../pkgs/kiro-dot-files/package.nix { };
  kiro-kvantum = pkgs.callPackage ../pkgs/kiro-kvantum/package.nix { };
  kiro-shell-configs = pkgs.callPackage ../pkgs/kiro-shell-configs/package.nix { };
  kiro-variety-config = pkgs.callPackage ../pkgs/kiro-variety-config/package.nix { };
in
{
  imports = [
    ./kiro-skel.nix
    ./kiro-cursor.nix
  ];
  kiro.cursor.enable = lib.mkDefault true;
  kiro.skel.packages = [
    kiro-dot-files
    kiro-kvantum
    kiro-shell-configs
    kiro-variety-config
  ];
  environment.systemPackages = [
    # the GTK theme and icons named in the copied GTK/Qt settings and in the dconf defaults below
    (pkgs.callPackage ../pkgs/kiro-arc-dawn/package.nix { })
    (pkgs.callPackage ../pkgs/surfn-kiro/package.nix { })
    # the paintings Kiro's Variety settings rotate
    (pkgs.callPackage ../pkgs/kiro-atelier-wallpapers/package.nix { })
    # used by the shell configs: oh-my-zsh and syntax highlighting in .zshrc, most as PAGER
    pkgs.oh-my-zsh
    pkgs.zsh-syntax-highlighting
    pkgs.most
    # used by their aliases: gpg-check, cls
    pkgs.gnupg
    pkgs.python3Packages.sparklines
  ];
  # Qt programs follow the copied qt5ct/qt6ct settings (icons, fonts, Kvantum's ArcDark), as Kiro's /etc/environment does
  qt.enable = lib.mkDefault true;
  qt.platformTheme = lib.mkDefault "qt5ct";
  # fish is the login shell, as on Kiro; root keeps bash. users.users.<name>.shell in configuration.nix still wins.
  programs.fish.enable = true;
  users.defaultUserShell = lib.mkOverride 900 pkgs.fish;
  users.users.root.shell = lib.mkOverride 900 pkgs.bashInteractive;
  # the copied Variety settings and .zshrc point at these through /run/current-system/sw/share
  environment.pathsToLink = [
    "/share/backgrounds"
    "/share/Kvantum"
    "/share/oh-my-zsh"
    "/share/zsh-syntax-highlighting"
  ];
  # Surfn-Kiro is CC BY-NC-SA 4.0 and the Atelier paintings may only be shared unchanged: nixpkgs counts both as unfree
  nixpkgs.config.allowUnfreePackages = [
    "surfn-kiro"
    "kiro-atelier-wallpapers"
  ];
  fonts.packages = [ pkgs.nerd-fonts.hack ];
  # the same GTK defaults as kiro-dot-files' /etc/dconf/db/local.d/10-kiro-x11.conf
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-theme = "Arc-Dawn-Dark";
        icon-theme = "Surfn-Kiro";
        cursor-theme = "Bibata-Modern-Ice";
        cursor-size = pkgs.lib.gvariant.mkInt32 24;
      };
    }
  ];
}
