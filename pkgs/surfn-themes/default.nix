# Every icon theme of a family from one recipe: Surfn, and ../neo-candy-themes with its own list. update.py writes sources.json.
# Surfn-Kiro is not in the list, it has its own recipe in ../surfn-kiro.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
  callPackage,
  adwaita-icon-theme,
  hicolor-icon-theme,
  sourcesFile ? ./sources.json,
}:

let
  sources = lib.importJSON sourcesFile;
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

  # neo-candy-icons ships the themes it builds on in the same repository
  foldersOf = source: [ source.theme ] ++ source.bundled or [ ];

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
        ${lib.concatMapStringsSep "\n" (folder: "cp -r usr/share/icons/${folder} $out/share/icons/") (
          foldersOf source
        )}
        ${lib.concatMapStrings (
          theme:
          lib.concatMapStrings (folder: ''
            ln -s ${packageOf theme}/share/icons/${folder} $out/share/icons/${folder}
          '') (if repoOf ? ${theme} then foldersOf sources.${repoOf.${theme}} else [ theme ])
        ) (lib.filter (theme: repoOf ? ${theme} || otherParents ? ${theme}) (ancestorsOf source.theme))}
        # neo-candy-icons-light takes its status icons from /usr/share/icons/breeze: use the breeze linked above
        find $out/share/icons -type l -lname '/usr/share/icons/*' | while read -r link; do
          ln -sfn "$out/share/icons/$(readlink "$link" | cut -d/ -f5-)" "$link"
        done
        # links to folders that are empty, and git does not keep those
        find $out/share/icons -xtype l -delete
        ${lib.concatMapStringsSep "\n" (
          folder: "gtk-update-icon-cache --force $out/share/icons/${folder}"
        ) (foldersOf source)}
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
