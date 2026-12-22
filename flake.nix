{
  description = "Kiro-NixOS: the packages and modules installed systems update from";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      # surfn-kiro is CC BY-NC-SA 4.0, unfree for nixpkgs; allowed by name, nothing else
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config.allowUnfreePackages = [
                "surfn-kiro"
                "kiro-atelier-wallpapers"
              ];
            }
          )
        );
    in
    {
      packages = forAllSystems (
        pkgs:
        nixpkgs.lib.genAttrs [
          "ohmychadwm"
          "kiro-dot-files"
          "kiro-shell-configs"
          "kiro-variety-config"
          "kiro-atelier-wallpapers"
          "kiro-rofi"
          "kiro-rofi-themes"
          "kiro-powermenu"
          "kiro-keybindings"
          "kiro-xfce"
          "kiro-arc-dawn"
          "surfn-kiro"
          "kiro-artwork"
          "mintstick"
          "kiro-sddm-simplicity"
          "plymouth-theme-kiro-logo"
          "kiro-system-files"
          "archlinux-logout"
        ] (name: pkgs.callPackage ./pkgs/${name}/package.nix { })
        // {
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.ohmychadwm;
        }
      );
      nixosModules = {
        ohmychadwm = ./modules/ohmychadwm.nix;
        kiro-xfce = ./modules/kiro-xfce.nix;
        kiro-dot-files = ./modules/kiro-dot-files.nix;
        kiro-apps = ./modules/kiro-apps.nix;
        kiro-system = ./modules/kiro-system.nix;
        # the whole Kiro-NixOS desktop; installed systems import this one
        kiro = ./modules/kiro.nix;
        default = self.nixosModules.ohmychadwm;
      };
      overlays.default = final: prev: {
        ohmychadwm = final.callPackage ./pkgs/ohmychadwm/package.nix { };
      };
      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
