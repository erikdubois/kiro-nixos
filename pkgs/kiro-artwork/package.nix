{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-artwork";
  version = "26.12";

  # only the wallpapers and the Kiro icons of kiro-system-files; the rest of that package is Arch system config
  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-system-files";
    rev = "f2547ea332f849f6fe10b673447ca66447de81e4";
    hash = "sha256-5PILXOswmRuoNS4yZ1FC6ZIqR/MjVbctAyCyJ6xDCd0=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 -t $out/share/backgrounds/kiro usr/share/backgrounds/kiro/*.jpg
    # the "kiro" icon of the XFCE menu button, and its colour variants
    install -Dm644 -t $out/share/icons/hicolor/scalable/apps usr/share/icons/hicolor/scalable/apps/*
    install -Dm644 LICENSE $out/share/licenses/kiro-artwork/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro wallpapers and logo icons";
    homepage = "https://github.com/kirodubes/kiro-system-files";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
