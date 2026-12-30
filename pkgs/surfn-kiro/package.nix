{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gtk3,
  callPackage,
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

  propagatedBuildInputs = [ hicolor-icon-theme ];

  dontBuild = true;
  dontDropIconThemeCache = true;
  # 14k icon symlinks; nothing to strip or patch
  dontStrip = true;
  dontPatchELF = true;
  dontPatchShebangs = true;
  dontRewriteSymlinks = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons
    cp -r usr/share/icons/Surfn-Kiro $out/share/icons/
    gtk-update-icon-cache --force $out/share/icons/Surfn-Kiro
    # index.theme: Inherits=breeze,gnome,hicolor
    ln -s ${callPackage ../breeze-icon-files/package.nix { }}/share/icons/breeze $out/share/icons/breeze
    install -Dm644 -t $out/share/licenses/surfn-kiro LICENSE LICENSE-breeze LICENSE-third-party

    runHook postInstall
  '';

  meta = {
    description = "Surfn-Kiro icon theme";
    homepage = "https://github.com/kirodubes/surfn-kiro";
    license = lib.licenses.cc-by-nc-sa-40;
    # after Plasma's breeze, before the one of ../surfn-themes; with equal priority NixOS prints a warning for each file
    priority = 9;
    platforms = lib.platforms.all;
  };
}
