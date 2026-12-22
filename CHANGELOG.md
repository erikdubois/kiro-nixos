# Changelog

## 2026.12.22

**What Changed**
- First version of this repo: the packages and modules an installed Kiro-NixOS updates from.
- README: links the launch video.
- README: says that the how-tos, such as NVIDIA's own driver, are on GitHub Discussions.

**Technical Details**
- `nixosModules.kiro` is the module an installed system imports. The packages follow the system's own nixpkgs.

**Files Modified**
- `flake.nix`, `modules/`, `pkgs/`, `README.md`
