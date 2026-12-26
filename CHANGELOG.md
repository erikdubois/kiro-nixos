# Changelog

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
