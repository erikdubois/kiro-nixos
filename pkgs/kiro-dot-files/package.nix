{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-dot-files";
  version = "26.12-07";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-dot-files";
    rev = "d1241698a14e1506ad706c76e63ef85e08d895dc";
    hash = "sha256-IdQ0rV4W53TyMQDIlLL3kqwoKD97dU3hvre7RWFr0yI=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro
    cp -r etc/skel $out/share/kiro/skel
    # Arch-only: AUR helper configs and launchers for Arch's electronN packages
    rm -r $out/share/kiro/skel/.config/paru $out/share/kiro/skel/.config/yay
    rm $out/share/kiro/skel/.local/share/applications/electron*.desktop

    # NixOS has no /usr/bin: start Variety by name, or every Xfce login shows an error box
    substituteInPlace $out/share/kiro/skel/.config/autostart/variety.desktop \
      --replace-fail Exec=/usr/bin/variety Exec=variety

    install -Dm644 LICENSE $out/share/licenses/kiro-dot-files/LICENSE

    runHook postInstall
  '';

  postFixup = ''
    source ${../skel-no-store-paths.sh}
    skelNoStorePaths $out/share/kiro/skel
  '';

  meta = {
    description = "Kiro's user dotfiles (the /etc/skel of a Kiro install)";
    homepage = "https://github.com/kirodubes/kiro-dot-files";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
