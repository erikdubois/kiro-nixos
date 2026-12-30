# Every Surfn icon theme from one recipe; sources.json is written by update.py.
# Surfn-Kiro is not in the list, it has its own recipe in ../surfn-kiro.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
  callPackage,
  adwaita-icon-theme,
  hicolor-icon-theme,
}:

let
  sources = lib.importJSON ./sources.json;
  repoOf = lib.mapAttrs' (repo: source: lib.nameValuePair source.theme repo) sources;

  breeze-icon-files = callPackage ../breeze-icon-files/package.nix { };

  # Parents outside the Surfn family. The others are skipped, as on Arch: Numix-Circle and Papirus from nixpkgs bring Qt, 900 MB.
  otherParents = {
    breeze = breeze-icon-files;
    breeze-dark = breeze-icon-files;
    Adwaita = adwaita-icon-theme;
  };

  parentsOf = theme: if repoOf ? ${theme} then sources.${repoOf.${theme}}.inherits else [ ];

  # The hook of hicolor-icon-theme links direct parents only. A colour names just Surfn, so its grandparents are added here.
  ancestorsOf =
    theme:
    map (item: item.key) (
      lib.genericClosure {
        startSet = map (key: { inherit key; }) (parentsOf theme);
        operator = item: map (key: { inherit key; }) (parentsOf item.key);
      }
    );

  packageOf = theme: if repoOf ? ${theme} then themes.${repoOf.${theme}} else otherParents.${theme};

  mkTheme =
    repo: source:
    stdenvNoCC.mkDerivation {
      pname = repo;
      version = "0-unstable-${source.date}";

      src = fetchFromGitHub {
        owner = "erikdubois";
        inherit repo;
        inherit (source) rev hash;
      };

      strictDeps = true;
      nativeBuildInputs = [ gtk3 ];
      propagatedBuildInputs = [ hicolor-icon-theme ];

      dontBuild = true;
      dontDropIconThemeCache = true;
      # thousands of small files; nothing to strip or patch
      dontStrip = true;
      dontPatchELF = true;
      dontPatchShebangs = true;
      dontRewriteSymlinks = true;

      installPhase = ''
        runHook preInstall

        mkdir -p $out/share/icons
        cp -r usr/share/icons/${source.theme} $out/share/icons/
        # links to folders that are empty, and git does not keep those
        find $out/share/icons -xtype l -delete
        gtk-update-icon-cache --force $out/share/icons/${source.theme}
        ${lib.concatMapStrings (theme: ''
          ln -s ${packageOf theme}/share/icons/${theme} $out/share/icons/${theme}
        '') (lib.filter (theme: repoOf ? ${theme} || otherParents ? ${theme}) (ancestorsOf source.theme))}
        install -Dm644 -t $out/share/licenses/${repo} LICENSE*

        runHook postInstall
      '';

      meta = {
        description = "${lib.replaceStrings [ "-" ] [ " " ] source.theme} icon theme";
        homepage = "https://github.com/erikdubois/${repo}";
        license = lib.licenses.${source.license};
        # another package with breeze, such as Plasma, wins; with equal priority NixOS prints a warning for each of its files
        priority = 10;
        platforms = lib.platforms.all;
      };
    };

  themes = lib.mapAttrs mkTheme sources;
in
themes
