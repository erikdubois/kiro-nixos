{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-atelier-wallpapers";
  version = "26.12-01";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-atelier-wallpapers";
    rev = "b7af558ce2b6502f6a5b0a8846093ea148d2c4e9";
    hash = "sha256-ibMHbWtGS1zniHOzgl1Ggp8xquIshrCYakM6ytUO4Bo=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 -t $out/share/backgrounds/kiro-atelier usr/share/backgrounds/kiro-atelier/*
    install -Dm644 LICENSE $out/share/licenses/kiro-atelier-wallpapers/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Wallpapers painted by Kiro Atelier";
    homepage = "https://github.com/kirodubes/kiro-atelier-wallpapers";
    # may be shared freely, but only unchanged
    license = {
      fullName = "Kiro Atelier wallpapers licence";
      url = "https://github.com/kirodubes/kiro-atelier-wallpapers/blob/main/LICENSE";
      free = false;
      redistributable = true;
    };
    platforms = lib.platforms.all;
  };
}
