# The Arc GTK theme in 55 colours, one package per colour: kiro-arc-casablanca, kiro-arc-slate-grey, ...
# Each has the four variants of Arc. Arc-Dawn has its own recipe in ../kiro-arc-dawn.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

let
  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-arc-themes";
    rev = "e2d552a7fff3f46c3a21d078813b6a67a1d0cf63";
    hash = "sha256-RgsuMwrjuFMT3Rc6+D6r4f8koKqfFrChsyk3iqdPV9E=";
  };

  # as in the folder names: Arc-Casablanca, Arc-Casablanca-Dark, ...
  colours = [
    "Aqua"
    "Archlinux-blue"
    "Arcolinux-blue"
    "Azul"
    "Azure"
    "Azure-dodger-blue"
    "Blood"
    "Blueberry"
    "Blue-sky"
    "Botticelli"
    "Bright-lilac"
    "Carnation"
    "Carolina-blue"
    "Casablanca"
    "Cornflower-blue"
    "Crimson"
    "Darkish"
    "Dodger-blue"
    "Dracul"
    "Emerald"
    "Evopop"
    "Fern"
    "Fire"
    "Froly"
    "Havelock"
    "Hibiscus"
    "Light-blue-grey"
    "Light-blue-surfn"
    "Light-salmon"
    "Mandy"
    "Mantis"
    "Medium-blue"
    "Niagara"
    "Nice-blue"
    "Numix"
    "Orchid"
    "Pale-grey"
    "Paper"
    "Pink"
    "Polo"
    "Punch"
    "Purpley"
    "Red-orange"
    "Red-violet"
    "Rusty-orange"
    "Sky-blue"
    "Slate-grey"
    "Smoke"
    "Soft-blue"
    "Tacao"
    "Tangerine"
    "Tory"
    "Twilight"
    "Vampire"
    "Warm-pink"
  ];

  mkTheme =
    colour:
    let
      pname = "kiro-arc-${lib.toLower colour}";
    in
    lib.nameValuePair pname (
      stdenvNoCC.mkDerivation {
        inherit pname;
        version = "26.10";

        # the source holds all colours, 560 MB: take the four folders straight from it
        dontUnpack = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall

          mkdir -p $out/share/themes
          for variant in "" -Dark -Darker -Lighter; do
            cp -r --no-preserve=mode "${src}/usr/share/themes/Arc-${colour}$variant" $out/share/themes/
          done
          install -Dm644 ${src}/LICENSE $out/share/licenses/${pname}/LICENSE

          runHook postInstall
        '';

        meta = {
          description = "Arc GTK theme in ${
            lib.replaceStrings [ "-" ] [ " " ] colour
          }, with its Dark, Darker and Lighter variants";
          homepage = "https://github.com/kirodubes/kiro-arc-themes";
          license = lib.licenses.gpl3Only;
          platforms = lib.platforms.all;
        };
      }
    );
in
lib.listToAttrs (map mkTheme colours)
