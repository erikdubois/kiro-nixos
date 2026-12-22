{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
  kdePackages,
  adwaita-icon-theme,
  hicolor-icon-theme,
}:

stdenvNoCC.mkDerivation {
  pname = "surfn-kiro";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "surfn-kiro";
    rev = "bca6f0869e142b74b01165591621cecf4c93b71d";
    hash = "sha256-9j7NY54ZQ0M7M+2bUHv4KrG7riSxi8csBoWCvu0LhEw=";
  };

  nativeBuildInputs = [ gtk3 ];

  # index.theme: Inherits=breeze,gnome,hicolor
  propagatedBuildInputs = [
    kdePackages.breeze-icons
    adwaita-icon-theme
    hicolor-icon-theme
  ];

  dontBuild = true;
  dontDropIconThemeCache = true;
  # breeze-icons brings Qt; an icon theme has no apps to wrap
  dontWrapQtApps = true;
  # 14k icon symlinks; nothing to strip or patch
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons
    cp -r usr/share/icons/Surfn-Kiro $out/share/icons/
    gtk-update-icon-cache --force $out/share/icons/Surfn-Kiro
    install -Dm644 -t $out/share/licenses/surfn-kiro LICENSE LICENSE-breeze LICENSE-third-party

    runHook postInstall
  '';

  meta = {
    description = "Surfn-Kiro icon theme";
    homepage = "https://github.com/kirodubes/surfn-kiro";
    license = lib.licenses.cc-by-nc-sa-40;
    platforms = lib.platforms.all;
  };
}
