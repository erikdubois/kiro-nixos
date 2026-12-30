# kiro.system: the system layer of an installed Kiro, on NixOS (Kiro-NixOS Milestone F).
# Login screen, boot splash and the services and tuning that Kiro's Calamares enables or kiro-system-files ships.
# Kiro's own files are linked where NixOS reads /etc drop-ins; the rest is set through NixOS options.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kiro.system;
  kiroPkg = name: pkgs.callPackage ../pkgs/${name}/package.nix { };
  systemFiles = kiroPkg "kiro-system-files";
  # Kiro's files under etc/ of kiro-system-files, linked to the same place in /etc
  # (listed by name: reading the package's directory would build it during evaluation)
  kiroEtcFiles = [
    "sysctl.d/99-kiro-optimizations.conf"
    "modprobe.d/amdgpu.conf"
    "modprobe.d/audio-hda.conf"
    "modprobe.d/blacklist-intel-me.conf"
    "modprobe.d/blacklist-watchdog.conf"
    "modprobe.d/bluetooth-usb.conf"
    "modprobe.d/disable-evbug.conf"
    "modprobe.d/intel-ethernet.conf"
    "modprobe.d/nobeep.conf"
    "modprobe.d/nvidia.conf"
    "modprobe.d/realtek-ethernet.conf"
    "modprobe.d/snd_pcsp.conf"
    "systemd/coredump.conf.d/10-kiro-coredump.conf"
    "systemd/journald.conf.d/10-kiro-journal.conf"
    "systemd/oomd.conf.d/10-kiro-oomd.conf"
    "systemd/system.conf.d/10-kiro-system.conf"
    "systemd/system.conf.d/90-memory-accounting.conf"
    "systemd/user.conf.d/10-kiro-user.conf"
  ];
in
{
  imports = [ ./kiro-cursor.nix ];

  options.kiro.system = {
    enable = lib.mkEnableOption "the Kiro system layer: login screen, services and system tuning";
    bootSplash = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Kiro's quiet boot with the kiro-logo Plymouth splash.";
    };
    kernels = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "The latest stable kernel by default and the LTS kernel as a second boot entry, like Kiro's linux + linux-lts.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        # Login screen: Kiro's SDDM theme, cursor and font (kde_settings.conf), numlock on (sddm.conf)
        services.displayManager.sddm = {
          theme = lib.mkDefault "edu-simplicity";
          # the theme imports QtQuick.VirtualKeyboard; Kiro's sddm.conf sets InputMethod=qtvirtualkeyboard
          extraPackages = [ pkgs.kdePackages.qtvirtualkeyboard ];
          autoNumlock = lib.mkDefault true;
          settings = {
            General.InputMethod = lib.mkDefault "qtvirtualkeyboard";
            Theme = {
              CursorTheme = lib.mkDefault "Bibata-Modern-Ice";
              Font = lib.mkDefault "Noto Sans,10,-1,0,50,0,0,0,0,0";
            };
          };
        };
        kiro.cursor.enable = lib.mkDefault true;
        # SDDM waits until udev has loaded the graphics driver. Started earlier, it sees seat0 change from simpledrm to
        # the real driver, opens a second screen and stops the first one with the automatic login (seen with nouveau).
        systemd.services.display-manager = lib.mkIf config.services.displayManager.sddm.enable {
          preStart = lib.mkBefore ''
            ${config.systemd.package}/bin/udevadm settle --timeout=10 || true
          '';
        };
        environment.systemPackages = [
          (kiroPkg "kiro-sddm-simplicity")
          (kiroPkg "kiro-enable-ssh")
        ];

        # Services Kiro's installer enables (services-systemd.conf, kiro_final)
        services.ananicy = {
          enable = lib.mkDefault true;
          package = lib.mkDefault pkgs.ananicy-cpp;
          rulesProvider = lib.mkDefault pkgs.ananicy-rules-cachyos;
        };
        # tuned + tuned-ppd, pinned to the performance profile like Kiro's ppd.conf
        services.tuned = {
          enable = lib.mkDefault true;
          ppdSettings.main.default = lib.mkDefault "performance";
        };
        # tuned-ppd's first start writes ppd_base_profile=balanced, which wins over ppd.conf's default
        # (Kiro's installer overwrites it in kiro_final). Seed Kiro's values before that; "f" only creates
        # missing files, so a profile picked later survives reboots.
        systemd.tmpfiles.settings.kiro-tuned = lib.mkIf config.services.tuned.enable {
          "/etc/tuned/ppd_base_profile".f.argument = "performance";
          "/etc/tuned/active_profile".f.argument = "throughput-performance";
          "/etc/tuned/profile_mode".f.argument = "manual";
        };
        hardware.bluetooth = {
          enable = lib.mkDefault true;
          # Kiro sets AutoEnable=true in /etc/bluetooth/main.conf
          powerOnBoot = lib.mkDefault true;
        };
        services.avahi = {
          enable = lib.mkDefault true;
          nssmdns4 = lib.mkDefault true;
        };
        # NetworkManager's resolvconf hook sends avahi a SIGHUP. When that comes while avahi is starting, it dies without an
        # error and its pid file blocks every later start.
        systemd.services.avahi-daemon = lib.mkIf config.services.avahi.enable {
          serviceConfig = {
            ExecStartPre = "+${pkgs.coreutils}/bin/rm -f /run/avahi-daemon/pid";
            Restart = lib.mkDefault "always";
            RestartSec = lib.mkDefault 1;
          };
        };
        # NixOS already runs fstrim.timer, systemd-timesyncd, logrotate and its own firewall by default
        services.fstrim.enable = lib.mkDefault true;
        # NixOS gives every desktop text-to-speech with 676 MB of voices; one voice per language, as on its own ISO
        nixpkgs.overlays = [
          (_: prev: {
            mbrola-voices = prev.mbrola-voices.override { languages = [ "*1" ]; };
          })
        ];
        hardware.enableRedistributableFirmware = lib.mkDefault true;

        # Memory: zram swap like Kiro's zram-generator.conf, systemd-oomd like its oomd drop-ins
        zramSwap = {
          enable = lib.mkDefault true;
          algorithm = lib.mkDefault "zstd";
          memoryPercent = lib.mkDefault 100;
          memoryMax = lib.mkDefault (8 * 1024 * 1024 * 1024);
          priority = lib.mkDefault 100;
        };
        systemd.oomd = {
          enable = lib.mkDefault true;
          enableSystemSlice = lib.mkDefault true;
          # A login is one cgroup, so a kill in user.slice closes the whole desktop: only app.slice below is watched, and
          # when memory runs out the kernel kills the biggest program
          enableUserSlices = lib.mkDefault false;
        };
        systemd.user.slices.app.sliceConfig = {
          ManagedOOMMemoryPressure = lib.mkDefault "kill";
          ManagedOOMMemoryPressureLimit = lib.mkDefault "80%";
        };

        # Kiro's tuning files, unchanged: sysctl, modprobe options and blacklists, systemd drop-ins
        environment.etc =
          lib.genAttrs kiroEtcFiles (f: {
            source = "${systemFiles}/etc/${f}";
          })
          // {
            "systemd/user.conf.d/20-kiro-oom.conf".text = ''
              [Manager]
              DefaultOOMScoreAdjust=0
              DefaultOOMPolicy=continue
            '';
          };
        systemd.tmpfiles.packages = [ systemFiles ];
        services.udev.packages = [ systemFiles ];
        boot.kernelModules = [ "ntsync" ];
        systemd.services."user@".serviceConfig = {
          Delegate = "cpu cpuset io memory pids";
          # with systemd's 100 and 200 the kernel kills PipeWire and D-Bus before the program that uses the memory
          OOMScoreAdjust = 0;
        };

        # limits.d/99-kiro.conf and 99-audio.conf (NixOS' pam_limits reads its own file, not limits.d)
        security.pam.loginLimits =
          map
            (
              l:
              {
                domain = "*";
              }
              // l
            )
            [
              {
                type = "soft";
                item = "nofile";
                value = "65535";
              }
              {
                type = "hard";
                item = "nofile";
                value = "1048576";
              }
              {
                type = "-";
                item = "nproc";
                value = "30000";
              }
              {
                type = "-";
                item = "memlock";
                value = "unlimited";
              }
              {
                type = "-";
                item = "msgqueue";
                value = "819200";
              }
            ]
          ++
            map
              (
                l:
                {
                  domain = "@audio";
                  type = "-";
                }
                // l
              )
              [
                {
                  item = "rtprio";
                  value = "99";
                }
                {
                  item = "memlock";
                  value = "unlimited";
                }
                {
                  item = "nice";
                  value = "-20";
                }
                {
                  item = "nproc";
                  value = "unlimited";
                }
              ];

        # sysctl sets kernel.dmesg_restrict; sudoers.d/dmesg-nopasswd lets wheel read it without a password
        security.sudo.extraRules = [
          {
            groups = [ "wheel" ];
            commands = [
              {
                command = "/run/current-system/sw/bin/dmesg";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];

        # xorg.conf.d/99-killX.conf: Ctrl+Alt+Backspace ends the X session
        services.xserver.enableCtrlAltBackspace = lib.mkDefault true;

        # The fonts Kiro installs and its configs refer to
        fonts.packages = with pkgs; [
          noto-fonts
          noto-fonts-color-emoji
          dejavu_fonts
          hack-font
          nerd-fonts.hack
        ];
      }

      (lib.mkIf cfg.kernels {
        boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
        # a second boot entry, so a bad kernel update never leaves the machine without a working kernel
        specialisation.lts.configuration = {
          boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
          system.nixos.tags = [ "lts" ];
        };
      })

      (lib.mkIf cfg.bootSplash {
        # Kiro: Plymouth kiro-logo, "quiet nowatchdog", systemd-boot console-mode max (NixOS' initrd is systemd already)
        boot.plymouth = {
          enable = lib.mkDefault true;
          theme = lib.mkDefault "kiro-logo";
          themePackages = [ (kiroPkg "plymouth-theme-kiro-logo") ];
        };
        boot.kernelParams = [
          "quiet"
          "nowatchdog"
        ];
        boot.consoleLogLevel = lib.mkDefault 3;
        # Each version keeps two kernels in /boot, about 130 MB; without a limit it fills up and updates fail
        boot.loader.systemd-boot.configurationLimit = lib.mkDefault 6;
        boot.loader.systemd-boot.consoleMode = lib.mkDefault "max";
      })
    ]
  );
}
