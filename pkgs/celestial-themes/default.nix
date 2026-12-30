# The Celestial GTK theme in 66 colours, one package per colour: celestial-sea, celestial-night-owl, ...
# Each has the normal, Dark and Light version, window borders for sharper screens (hdpi, xhdpi) and the Kvantum theme.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

let
  src = fetchFromGitHub {
    owner = "erikdubois";
    repo = "celestial-themes";
    rev = "381f4fa35498b4d437630ec4ea1fd47a97199554";
    hash = "sha256-N94fwImsU7JJhq4z26JG1GRO3ANu0phpaoRQXNC3w4I=";
  };

  # as in the folder names: Celestial-Sea, Celestial-Sea-Dark, ...
  colours = [
    "Aliz"
    "Aqua"
    "Archlinux-blue"
    "Arcolinux-blue"
    "Azul"
    "Azure-dodger-blue"
    "Azure"
    "Blood"
    "Blue-sky"
    "Blueberry"
    "Botticelli"
    "Bright-lilac"
    "Carnation"
    "Carolina-blue"
    "Casablanca"
    "Cornflower-blue"
    "Crimson"
    "Darkish"
    "Dawn"
    "Denim"
    "Dodger-blue"
    "Dracul"
    "Emerald"
    "Evopop"
    "Fern"
    "Fire"
    "Froly"
    "Havelock"
    "Hibiscus"
    "Indigo"
    "Jasmine"
    "Light-blue-grey"
    "Light-blue-surfn"
    "Light-salmon"
    "Mandarin"
    "Mandy"
    "Mantis"
    "Medium-blue"
    "Neon-blue"
    "Niagara"
    "Nice-blue"
    "Night-owl"
    "Numix"
    "Orchid"
    "Pale-grey"
    "Paper"
    "Pink"
    "Polo"
    "Pueril"
    "Punch"
    "Purpley"
    "Red-orange"
    "Red-violet"
    "Rusty-orange"
    "Sea"
    "Sky-blue"
    "Slate-grey"
    "Slateblue"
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
      pname = "celestial-${lib.toLower colour}";
    in
    lib.nameValuePair pname (
      stdenvNoCC.mkDerivation {
        inherit pname;
        version = "26.11";

        # the source holds all colours, 1 GB: take the folders straight from it
        dontUnpack = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall

          mkdir -p $out/share/themes $out/share/Kvantum
          for mode in "" -Dark -Light; do
            for size in "" -hdpi -xhdpi; do
              cp -r --no-preserve=mode "${src}/Celestial-${colour}$mode$size" $out/share/themes/
            done
            if [ -d "${src}/Kvantum/Celestial-${colour}$mode" ]; then
              cp -r --no-preserve=mode "${src}/Kvantum/Celestial-${colour}$mode" $out/share/Kvantum/
            fi
          done

          runHook postInstall
        '';

        meta = {
          description = "Celestial GTK theme in ${
            lib.replaceStrings [ "-" ] [ " " ] colour
          }, with its Dark and Light versions";
          homepage = "https://github.com/erikdubois/celestial-themes";
          license = lib.licenses.gpl3Only;
          platforms = lib.platforms.all;
        };
      }
    );
in
lib.listToAttrs (map mkTheme colours)
