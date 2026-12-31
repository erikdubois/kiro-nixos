# Changelog

## 2026.12.31

**What Changed**
- **README: 19 pictures of the looks** of Kiro-NixOS Premium, three of them on both desktops side by side. They are on our website, so an update of your system does not download them.
- **Ctrl+Alt+H in Ohmychadwm opens Kiro-NixOS Premium**, from the first login of every new user. The app added the key itself, but only once it
  had been opened. Xfce already had it.
- **Newer Ohmychadwm (30 December),** for new users:
  - on a laptop the battery icon is in the tray, and the bar can show the battery (menu: Status modules)
  - Auto-lock is in the menu again (Trigger > Toggle): it locks after 10 minutes and is still on after the next login
  - the sound icon is dark on a light bar
- **NVIDIA with picom: the desktop comes back after waking from sleep,** for everyone.
- **Full-screen games show again in Ohmychadwm.** A game that opens at the size of the screen, such as Xonotic, ran but only the wallpaper was visible.

**Technical Details**
- `pkgs/ohmychadwm`: the key that starts `ohmychadwm-tweak-tool` on Arch starts `kirotux-xfce-premium` here, in `sxhkdrc` and the three key lists.
  The build stops when one of them has no such line. Someone who already has an Ohmychadwm folder keeps their own keys.

- `ohmychadwm` `3568aa0` (was `8be5080`), with `xautolock`, `xprop` and `glxinfo`. The key for the Virtual Machine Tweak Tool goes out, that app does not
  exist here. `ohmychadwm-sound-icon` stays: people's own copy of `run.sh` still calls it. `exec-ohmychadwm` starts `ohmychadwm-resume-redraw`.
- `nixos-menu.sh`: the toggle and hardware menus are Ohmychadwm's own again.
- `fastcompmgr-border.patch`: fastcompmgr fetched a window's new picture only when its width or height changed. Going full screen can remove only the
  border, which also makes a new picture. Tested with Xonotic on Intel and on NVIDIA's own driver, with and without the patch.

**Files Modified**
- `README.md`
- `pkgs/ohmychadwm/package.nix`, `pkgs/ohmychadwm/nixos-menu.sh`
- New: `pkgs/ohmychadwm/fastcompmgr-border.patch`

## 2026.12.30

**What Changed**
- **README: the video about Kiro-NixOS Premium**, below the first video.
- **All 103 Surfn icon themes are packages in this flake**, also for a NixOS without the Kiro desktop: `surfn`,
  `surfn-papirus-bluegrey`, `surfn-tela-nord` and so on. The README shows how to install them, on
  Kiro-NixOS and on any other NixOS.
- **The Arc GTK theme in 55 more colours**: `kiro-arc-casablanca`, `kiro-arc-slate-grey` and so on, next to `kiro-arc-dawn`.
- **All 97 neo-candy icon themes and the Celestial GTK theme in 66 colours**: `neo-candy-icons`, `neo-candy-papirus-red`, `celestial-sea` and so on.
- **Surfn-Kiro falls back to the Breeze icons again.** Icons that Surfn-Kiro does not have itself were missing on NixOS.
- **Updating works with the newest NixOS packages again.** NixOS dropped Redshift; the night light in the Ohmychadwm menu now uses
  Gammastep. Insync builds again too.
- **34 more themes, icon sets and mouse pointers** that NixOS does not have, or only in other colours: Colloid in Nord, Dracula, Gruvbox, Everforest and
  Catppuccin, Vimix, Layan, Material Palenight, Gruvbox Material, Bibata in four more colours and in moving rainbow, Sweet, McMojave, Fluent and more.
- **Apps that the installer brings along** are added to the new user's own profile at the first login. An update leaves them alone, and an
  app you remove does not come back.
- **Plank Reloaded, the dock Kiro uses on Arch,** and 200 dock themes: `plank-reloaded` and `kiro-plank-themes`.
- **Network printers and other computers are always found.** Now and then the service that finds them (avahi) stopped while the computer was
  starting and stayed off until the next restart. `kes` and every rebuild then ended with an error, although the change went through.

**Technical Details**
- `pkgs/more-themes`: mostly the nixpkgs recipe with another colour, else the maker's own installer or ready folders. All 34 built in a VM.
  Folder names are those of the Arch packages, so the looks in our apps find them (links where nixpkgs uses another name).
- `modules/kiro-user-packages.nix`: a user service reads `/var/lib/kiro/user-packages` (store paths the installer copied to the disk) and runs
  `nix profile add` once for each, with a temporary folder that is removed after it: Nix leaves a copy of the whole profile there.
- `pkgs/plank-reloaded`: the wrapper starts `libexec/plank`, so the process is called `plank` and not `.plank-wrapped`. `services.bamf` is on in the
  Xfce module: a dock needs it to know which window belongs to which program.
- `modules/kiro-system.nix`: NetworkManager's resolvconf hook sends avahi a SIGHUP; during its start that kills it and its pid file blocks every
  later start. The pid file now goes before each start and the service restarts itself. Provoked in a VM: killed at start 4 of 5 times,
  0 of those came back without the fix, all of them with it.
- The six pictures in the README are on kiroproject.be, not in this repository: every system that updates downloads the repository.
- `pkgs/arc-themes`: one recipe with a list of colours, all from the `kiro-arc-themes` repository. Tested in a VM: all 55 build and have the
  same files as the repository.
- `pkgs/neo-candy-themes`: made with the recipe of `pkgs/surfn-themes` and its own list (`update.py FOLDER neo-candy`). `pkgs/celestial-themes`: like Arc, without the
  Plasma files. Tested in a VM: all 163 build and have the same files as their repositories.
- `neo-candy-icons-light` takes 425 status icons from `/usr/share/icons/breeze`, a path NixOS does not have: these links now go to the Breeze in the package.
- `pkgs/ohmychadwm`: `gammastep` in place of `redshift`, and `nixos-menu.sh` has its own night light. That file is read from the
  system, so it also reaches users with an older copy of the menu in their home folder.
- `modules/kiro-app-groups.nix`: Insync ships a damaged debug file that the newer `patchelf` refuses; it is deleted before that step.
- Tested in a VM with nixos-unstable of 2026-12-28: the complete system with all apps builds and starts, and the night light goes on and off.
- `pkgs/surfn-themes`: one recipe for all themes. `sources.json` holds the commit, hash, licence and parent themes of each; `update.py`
  writes it from local clones with git only, no Nix needed.
- Every package links its parent themes, also those of its parents. Numix, Papirus and other parents outside Surfn are left out:
  from nixpkgs they bring Qt.
- `pkgs/breeze-icon-files`: Breeze without its library, so without Qt. `surfn-kiro` is 94 MB with it, against 911 MB with `breeze-icons`.
- The Surfn packages have a lower priority, so Plasma's own Breeze wins. Otherwise a rebuild printed 108,000 warnings.
- `surfn-kiro` had `dontFixup`, and that phase links the parent themes.
- Part of the themes are CC BY-NC-SA 4.0, unfree for nixpkgs: the flake allows them by name.
- Tested in a VM: all 103 build, and each has the same icons as its repository.

**Files Modified**
- `flake.nix`, `README.md`, `CHANGELOG.md`, `pkgs/surfn-kiro/package.nix`, `pkgs/ohmychadwm/package.nix`, `pkgs/ohmychadwm/nixos-menu.sh`,
  `modules/kiro-app-groups.nix`, `modules/kiro-system.nix`, `modules/kiro-xfce.nix`, `modules/kiro.nix`
- New: `modules/kiro-user-packages.nix`, `pkgs/more-themes/default.nix`, `pkgs/plank-reloaded/package.nix`, `pkgs/kiro-plank-themes/package.nix`, `pkgs/arc-themes/default.nix`, `pkgs/celestial-themes/default.nix`, `pkgs/neo-candy-themes/`, `pkgs/surfn-themes/`, `pkgs/breeze-icon-files/package.nix`

## 2026.12.26

**What Changed**
- README: explains how to change the kernel, how to install NVIDIA's own driver, and how to go back from either.

**Technical Details**
- Short versions of the two how-tos on GitHub Discussions (188 and 186); the kernel table and the older NVIDIA cards stay there.

**Files Modified**
- `README.md`, `CHANGELOG.md`

## 2026.12.23

**What Changed**
- **Low memory no longer closes the whole desktop.** When memory got tight, `systemd-oomd` could end the complete login
  session with every open program. Now the kernel ends the program that uses the most memory, and the desktop, sound and
  D-Bus stay up. Active after the update and a restart.
- **Automatic login works every time on NVIDIA cards with the open driver (nouveau).** Now and then the login screen appeared
  instead of the desktop. Active after the update and a restart; the desktop can appear a few seconds later than before.

**Technical Details**
- `systemd.oomd.enableUserSlices` is off and only the user's `app.slice` is watched (80%): a login is one cgroup, so a kill in `user.slice` closed the desktop.
- `OOMScoreAdjust=0` on `user@.service`, plus `DefaultOOMScoreAdjust=0` and `DefaultOOMPolicy=continue` for user services.
- Tested in a VM: rebuild and restart, no failed units; with memory and swap full only the test program was killed.
- `display-manager` runs `udevadm settle` (10 seconds at most) first. SDDM started about 0.6 seconds before nouveau was ready, saw the
  seat change, and stopped its first screen with the session in it. On an RTX 2060: 2 of 5 restarts failed without it, 0 of 8 with it.

**Files Modified**
- `modules/kiro-system.nix`, `CHANGELOG.md`

## 2026.12.22

**What Changed**
- First version of this repo: the packages and modules an installed Kiro-NixOS updates from.
- README: links the launch video.
- README: says that the how-tos, such as NVIDIA's own driver, are on GitHub Discussions.

**Technical Details**
- `nixosModules.kiro` is the module an installed system imports. The packages follow the system's own nixpkgs.

**Files Modified**
- `flake.nix`, `modules/`, `pkgs/`, `README.md`
