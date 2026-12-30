{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-plank-themes";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-plank-themes";
    rev = "8a97c1fb8795c9d3864413d775e958dd4624e604";
    hash = "sha256-RnGP2PVFkgRVFFgKJE4sLglL3AQ/4iVRPAQckvRTdVE=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share
    cp -r usr/share/plank $out/share/
    install -Dm644 -t $out/share/licenses/kiro-plank-themes LICENSE
    runHook postInstall
  '';

  meta = {
    description = "200 themes for the Plank dock";
    homepage = "https://github.com/kirodubes/kiro-plank-themes";
    # part of the themes may only be shared unchanged
    license = with lib.licenses; [
      gpl3Plus
      cc-by-nc-nd-40
    ];
    platforms = lib.platforms.linux;
  };
}
