# kiro-nixos

The packages and modules an installed Kiro-NixOS updates from. Your system finds them by itself, through
`/etc/nixos/flake.nix`; there is nothing to download here.

**Watch the video (4:16):** how it started, what makes NixOS different, and what you choose in the installer.

[![Kiro-NixOS: the Kiro desktop on NixOS](https://img.youtube.com/vi/ZIYRQvEonIU/hqdefault.jpg)](https://youtu.be/ZIYRQvEonIU)

- **Update Kiro and NixOS:** `kiro-nixos-update`, or Update in the Ohmychadwm menu.
- **Go back to the version before:** `rollback`, or pick an older version in the boot menu.
- **Add or remove apps:** edit `/etc/nixos/configuration.nix`, then run
  `sudo nixos-rebuild switch --flake /etc/nixos`. The names of the Kiro apps you can leave out are in
  [modules/kiro-app-groups.nix](modules/kiro-app-groups.nix).

**How-tos** are on GitHub Discussions, such as [installing NVIDIA's own driver](https://github.com/kirodubes/kiro-discussions/discussions/186).

What changed: [CHANGELOG.md](CHANGELOG.md). Questions: https://github.com/kirodubes/kiro-discussions/discussions
