# The apps of a Kiro install.
# Left out on purpose: XFCE itself (services.xserver.desktopManager.xfce), ohmychadwm's runtime deps
# (pkgs/ohmychadwm), libraries, and the disk/boot tools of the Arch live ISO.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kiro.apps;
  # libvirtd, for virt-manager, is enabled per host
  optionalApps = lib.concatMap (group: group.apps) (import ./kiro-app-groups.nix pkgs);
  unknown = lib.subtractLists (map (app: app.id) optionalApps) cfg.exclude;
  kept = lib.filter (app: !lib.elem app.id cfg.exclude) optionalApps;
in
{
  options.kiro.apps.exclude = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [
      "spotify"
      "vscode"
    ];
    description = "Kiro apps to leave out; modules/kiro-app-groups.nix has the names. The installer's Apps page writes this.";
  };

  config = {
    # a warning, not an error: an app that leaves Kiro later must not stop someone's update
    warnings = lib.optional (
      unknown != [ ]
    ) "kiro.apps.exclude: not a Kiro app that can be left out: ${lib.concatStringsSep ", " unknown}";

    nixpkgs.config.allowUnfree = true;

    programs.firefox.enable = lib.mkDefault (!lib.elem "firefox" cfg.exclude);

    environment.systemPackages =
      lib.filter (p: p != null) (map (app: app.package) kept)
      ++ (with pkgs; [
        # graphics and media
        ristretto
        # files and disks
        nemo
        # system
        btop
        lshw
        dconf-editor
        lxappearance
        pavucontrol
        # gittyup left out: fails to build in nixpkgs 26.11 (cmake cannot resolve libssh2)
        yad
        zenity
        kdePackages.qtstyleplugin-kvantum
        libsForQt5.qtstyleplugin-kvantum
        libsForQt5.qt5ct
        qt6Packages.qt6ct
        system-config-printer
        xfce4-dict
        xfce4-notes-plugin
        xfce4-sensors-plugin
        xfce4-whiskermenu-plugin

        # command line
        fastfetch
        bat
        eza
        fd
        ripgrep
        duf
        ncdu
        tree
        tldr
        most
        tmux
        starship
        chafa
        sysz
        # system info
        inxi
        hwinfo
        cpuid
        lm_sensors
        pciutils
        usbutils
        dmidecode
        smartmontools
        nvme-cli
        # make and check the file systems a Kiro install can
        btrfs-progs
        exfatprogs
        f2fs-tools
        ntfs3g
        xfsprogs
        # files and network
        _7zz
        # Arch's 7zip calls it 7z, and so do the shell functions
        (runCommand "7z" { } ''
          mkdir -p $out/bin
          ln -s ${_7zz}/bin/7zz $out/bin/7z
        '')
        unrar
        unzip
        rsync
        wget
        imagemagick
      ]);

    # shells need to be registered in /etc/shells
    programs.fish.enable = true;
    programs.zsh.enable = true;
    # plocate needs its indexer
    services.locate = {
      enable = true;
      package = pkgs.plocate;
    };
    # Most printers work driverless; these cover older ones, as on Kiro
    services.printing.drivers = [
      pkgs.hplip
      pkgs.gutenprint
    ];
    # Some printers (Canon TS6300) advertise a secure connection and then refuse it, so nothing got printed
    services.printing.browsed.package = lib.mkDefault (
      pkgs.cups-browsed.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./cups-browsed-refused-tls.patch ];
      })
    );
    # The printer "pdf" saves to ~/PDF instead of a folder below /var/spool
    services.printing.cups-pdf = {
      enable = lib.mkDefault true;
      instances.pdf = {
        installPrinter = false;
        settings.Out = lib.mkDefault "\${HOME}/PDF";
      };
    };
    # Added here instead of by the module, for TitlePref: name the file after the document. The PPD wins over the settings.
    hardware.printers.ensurePrinters =
      lib.mkIf (config.services.printing.enable && config.services.printing.cups-pdf.enable)
        [
          {
            name = "pdf";
            description = "Print to PDF (in ~/PDF)";
            model = "CUPS-PDF_opt.ppd";
            deviceUri = "cups-pdf:/pdf";
            ppdOptions.TitlePref = "1";
          }
        ];
    # Scanners for simple-scan: airscan finds network scanners, hplip adds older HP ones
    hardware.sane = {
      enable = lib.mkDefault true;
      extraBackends = [
        pkgs.sane-airscan
        pkgs.hplip
      ];
      # airscan replaces it; both list the same scanner and escl failed on an HP Envy 6500e
      disabledDefaultBackends = [ "escl" ];
    };
  };
}
