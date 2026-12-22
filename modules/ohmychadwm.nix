# programs.ohmychadwm: the ohmychadwm session with everything it needs (Kiro-NixOS Milestone B).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.ohmychadwm;
  kiroPkg = name: pkgs.callPackage ../pkgs/${name}/package.nix { };
  kiro-rofi = kiroPkg "kiro-rofi";
  kiro-powermenu = kiroPkg "kiro-powermenu";
  # Without a prepared picture betterlockscreen locks with a plain colour. Prepare Kiro's wallpaper once, in the
  # background of the first login, so the first lock is instant; a picture the user chose is never replaced.
  lockPicture = pkgs.writeShellScript "kiro-lock-picture" ''
    [ -e "$HOME/.cache/betterlockscreen" ] && exit 0
    sleep 5 # the session may still set the screen resolution
    exec ${lib.getExe' pkgs.coreutils "nice"} ${lib.getExe pkgs.betterlockscreen} -q \
      -u ${kiroPkg "kiro-artwork"}/share/backgrounds/kiro/kiro-wallpaper.jpg
  '';
in
{
  imports = [ ./kiro-skel.nix ];

  options.programs.ohmychadwm = {
    enable = lib.mkEnableOption "the ohmychadwm session (chadwm, slstatus and the Kiro session config)";
    theme = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "dracula";
      description = "chadwm colour theme (a file in chadwm/themes, without .h); null keeps the repo default.";
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../pkgs/ohmychadwm/package.nix { inherit (cfg) theme; };
      defaultText = lib.literalExpression "the ohmychadwm package of this flake, built with `theme`";
      description = "The ohmychadwm package.";
    };
    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.picom ]";
      description = "Extra packages to install with the session.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.xserver.enable = true;
    services.displayManager.sessionPackages = [ cfg.package ];
    services.displayManager.sddm.enable = lib.mkDefault true;

    environment.systemPackages = [
      cfg.package
      (kiroPkg "kiro-rofi-themes")
      (kiroPkg "kiro-keybindings")
      kiro-powermenu
      # Super+X and Super+Ctrl+L; betterlockscreen itself is also in the ohmychadwm menu
      (kiroPkg "archlinux-logout")
      pkgs.betterlockscreen
      pkgs.i3lock-fancy
      pkgs.ffmpegthumbnailer
      pkgs.file-roller
    ]
    ++ cfg.package.runtimeDeps
    ++ cfg.extraPackages;
    # run.sh starts pasystray; its own autostart file would put a second speaker next to the one in the Xfce panel
    environment.etc."xdg/autostart/pasystray.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=PulseAudio System Tray
      Exec=pasystray
      NotShowIn=XFCE;
    '';
    # rofi finds the Kiro themes in /run/current-system/sw/share/rofi/themes
    # and archlinux-betterlockscreen its wallpapers in the same place
    environment.pathsToLink = [
      "/share/rofi"
      "/share/archlinux-betterlockscreen"
      # the menu's NixOS overrides and the packaged config for "reset to default"
      "/share/ohmychadwm"
    ];
    # ~/.config/rofi and ~/.config/powermenu, copied at the first login
    kiro.skel.packages = [
      kiro-rofi
      kiro-powermenu
    ];

    services.xserver.displayManager.sessionCommands = "${lockPicture} >/dev/null 2>&1 &";

    fonts.packages = [
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.noto-fonts-cjk-sans
      pkgs.hack-font
    ];

    # services the PKGBUILD optdepends and ATT pull in on Arch
    networking.networkmanager.enable = lib.mkDefault true;
    security.polkit.enable = true;
    # PAM for i3lock-fancy (the powermenu's Lock) and betterlockscreen, both built on
    # i3lock-color; without it the password never unlocks
    programs.i3lock = {
      enable = true;
      package = lib.mkDefault pkgs.i3lock-color;
    };
    security.rtkit.enable = lib.mkDefault true;
    services.pulseaudio.enable = lib.mkDefault false;
    services.pipewire = {
      enable = lib.mkDefault true;
      alsa.enable = lib.mkDefault true;
      pulse.enable = lib.mkDefault true;
    };
    programs.thunar.enable = true;
    programs.thunar.plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
    services.tumbler.enable = lib.mkDefault true;
    services.gvfs.enable = lib.mkDefault true;
    services.udisks2.enable = lib.mkDefault true;
    services.gnome.gnome-keyring.enable = lib.mkDefault true;
    # blueberry is gone from nixpkgs; blueman replaces it (package.nix points run.sh at blueman-applet)
    services.blueman.enable = lib.mkDefault true;
  };
}
