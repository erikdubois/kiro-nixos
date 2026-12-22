{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-variety-config";
  version = "26.12-01";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-variety-config";
    rev = "578aaeba773e1e073f535eaf3919bf8d872759f2";
    hash = "sha256-8sXQpViqcK2pKHjIDlrws2aoMAwCAerJ2p1mu6GkPS4=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro
    cp -r etc/skel $out/share/kiro/skel
    # NixOS has no /usr/share: the wallpapers are in the system profile
    variety=$out/share/kiro/skel/.config/variety
    sed -i 's#/usr/share/backgrounds#/run/current-system/sw/share/backgrounds#' \
      $variety/variety.conf $variety/wallpaper/wallpaper.jpg.txt
    if grep -rn /usr/share/backgrounds $variety; then
      echo "wallpaper paths that do not exist on NixOS are left"
      exit 1
    fi

    install -Dm644 LICENSE $out/share/licenses/kiro-variety-config/LICENSE

    runHook postInstall
  '';

  postFixup = ''
    source ${../skel-no-store-paths.sh}
    skelNoStorePaths $out/share/kiro/skel
  '';

  meta = {
    description = "Kiro's settings and wallpaper scripts for Variety";
    homepage = "https://github.com/kirodubes/kiro-variety-config";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
