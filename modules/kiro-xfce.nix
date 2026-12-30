# programs.kiro-xfce: XFCE with the Kiro look, as a "Kiro Xfce" session next to ohmychadwm (Kiro-NixOS Milestone C).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.kiro-xfce;
  kiroPkg = name: pkgs.callPackage ../pkgs/${name}/package.nix { };
in
{
  imports = [
    ./kiro-skel.nix
    ./kiro-cursor.nix
  ];

  options.programs.kiro-xfce = {
    enable = lib.mkEnableOption "XFCE with the Kiro configuration, themes and icons";
    package = lib.mkOption {
      type = lib.types.package;
      default = kiroPkg "kiro-xfce";
      defaultText = lib.literalExpression "the kiro-xfce package of this flake";
      description = "The kiro-xfce package (skel, session entry and session helpers).";
    };
    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.xfce4-weather-plugin ]";
      description = "Extra packages to install with the session.";
    };
  };

  # Hide the stock "Xfce Session" from the greeter, so only "Kiro Xfce" is listed. NixOS has no option to drop one
  # session, so this adds a filter to the existing list; nixpkgs derives the rest (sessionData) from it.
  options.services.displayManager.sessionPackages = lib.mkOption {
    apply =
      packages:
      if cfg.enable then
        builtins.filter (pkg: !(builtins.elem "xfce" (pkg.providedSessions or [ ]))) packages
      else
        packages;
  };

  config = lib.mkIf cfg.enable {
    services.xserver.enable = true;
    services.xserver.desktopManager.xfce.enable = true;
    services.displayManager.sessionPackages = [ cfg.package ];
    services.displayManager.sddm.enable = lib.mkDefault true;
    # a dock needs it to see which window belongs to which program
    services.bamf.enable = lib.mkDefault true;

    # ~/.config/xfce4, ~/.config/Thunar and the clipman autostart, copied before xfconfd starts
    kiro.skel.packages = [ cfg.package ];
    # Thunar's "Kiro Atelier" action opens /run/current-system/sw/share/kiro-xfce
    environment.pathsToLink = [
      "/share/kiro-xfce"
      "/share/backgrounds"
    ];

    # Surfn-Kiro is CC BY-NC-SA 4.0, which nixpkgs counts as unfree
    nixpkgs.config.allowUnfreePackages = [ "surfn-kiro" ];

    kiro.cursor.enable = lib.mkDefault true;
    environment.systemPackages = [
      (kiroPkg "kiro-arc-dawn")
      (kiroPkg "surfn-kiro")
      (kiroPkg "kiro-artwork")
      (kiroPkg "kiro-keybindings")
      pkgs.arc-theme
      # panel plugins and tools named in the Kiro panel, autostart and keyboard shortcuts
      pkgs.xfce4-whiskermenu-plugin
      pkgs.xfce4-pulseaudio-plugin
      pkgs.xfce4-clipman-plugin
      pkgs.xfce4-screenshooter
      pkgs.xfce4-taskmanager
      pkgs.alacritty
      pkgs.pavucontrol
      pkgs.pamixer
      pkgs.playerctl
      pkgs.brightnessctl
      # kiro-xfce-resume-redraw and kiro-xfce-print-applet-logout
      pkgs.mesa-demos
      pkgs.xprop
      pkgs.glib
    ]
    ++ cfg.extraPackages;

    fonts.packages = [ pkgs.noto-fonts ];

    networking.networkmanager.enable = lib.mkDefault true;
    security.rtkit.enable = lib.mkDefault true;
    services.pulseaudio.enable = lib.mkDefault false;
    services.pipewire = {
      enable = lib.mkDefault true;
      alsa.enable = lib.mkDefault true;
      pulse.enable = lib.mkDefault true;
    };
    programs.thunar.plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
    services.gvfs.enable = lib.mkDefault true;
    services.udisks2.enable = lib.mkDefault true;
  };
}
