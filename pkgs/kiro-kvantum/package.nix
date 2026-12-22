{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  arc-kde-theme,
}:

# Kiro's Kvantum setting (ArcDark, the look of Qt programs) with the Arc themes for Kvantum it needs.
# On Arch the themes come from kiro-arc-kde, which also holds 30 MB for Plasma.
stdenvNoCC.mkDerivation {
  pname = "kiro-kvantum";
  version = "26.09-01";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-kvantum";
    rev = "6ee4aef2d962ddcca230d465013195abab0d8dc0";
    hash = "sha256-xY5TaX9IR/jtWuQW5+a13M98Os9R1yW4J1HcMyENf90=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro
    cp -r etc/skel $out/share/kiro/skel
    cp -r --no-preserve=mode ${arc-kde-theme}/share/Kvantum $out/share/Kvantum
    install -Dm644 LICENSE $out/share/licenses/kiro-kvantum/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro's Kvantum setting with the Arc themes";
    homepage = "https://github.com/kirodubes/kiro-kvantum";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
