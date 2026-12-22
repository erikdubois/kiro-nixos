{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-arc-dawn";
  version = "26.10";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-arc-dawn";
    rev = "58b1056d5a2ec3979696578b84c9f875cdd4d684";
    hash = "sha256-4MoJnp2gggkeMeNsXDvMHh6mlfdmu5HYcmuQqmxHCtU=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/themes
    cp -r usr/share/themes/. $out/share/themes/
    install -Dm644 LICENSE $out/share/licenses/kiro-arc-dawn/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Arc-Dawn GTK themes (Arc-Dawn, Arc-Dawn-Dark, Arc-Dawn-Darker) used by Kiro";
    homepage = "https://github.com/kirodubes/kiro-arc-dawn";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
