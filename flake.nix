{
  description = "Kiro-NixOS: the packages and modules installed systems update from";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      iconSources =
        builtins.fromJSON (builtins.readFile ./pkgs/surfn-themes/sources.json)
        // builtins.fromJSON (builtins.readFile ./pkgs/neo-candy-themes/sources.json);
      # surfn-kiro and part of the Surfn and neo-candy themes are CC BY-NC-SA 4.0, unfree for nixpkgs; allowed by name, nothing else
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
                "kiro-plank-themes"
              ]
              ++ builtins.filter (name: iconSources.${name}.license == "cc-by-nc-sa-40") (
                builtins.attrNames iconSources
              );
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
          "plank-reloaded"
          "kiro-plank-themes"
        ] (name: pkgs.callPackage ./pkgs/${name}/package.nix { })
        # surfn, surfn-papirus-bluegrey, surfn-tela-nord, ...: all Surfn icon themes
        // pkgs.callPackages ./pkgs/surfn-themes { }
        # kiro-arc-aqua, kiro-arc-casablanca, ...: the Arc theme in 55 colours
        // pkgs.callPackages ./pkgs/arc-themes { }
        # celestial-sea, celestial-night-owl, ...: another GTK theme, in 66 colours
        // pkgs.callPackages ./pkgs/celestial-themes { }
        # neo-candy-icons, neo-candy-papirus-red, ...: all neo-candy icon themes
        // pkgs.callPackages ./pkgs/neo-candy-themes { }
        # colloid-gtk-nord, bibata-modern-pink, ...: themes and colours that nixpkgs does not have
        // pkgs.callPackages ./pkgs/more-themes { }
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
