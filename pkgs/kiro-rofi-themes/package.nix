{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-rofi-themes";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-rofi-themes";
    rev = "49cce844aae6a0e84130070a93cbd9d329198309";
    hash = "sha256-M9cmrA53lwKdjX5hVW9gBUHU8BI5+Ao8T32C5RJvsA0=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 -t $out/share/rofi/themes usr/share/rofi/themes/*.rasi
    install -Dm644 LICENSE $out/share/licenses/kiro-rofi-themes/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro's rofi themes (Arc colour variants)";
    homepage = "https://github.com/kirodubes/kiro-rofi-themes";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
