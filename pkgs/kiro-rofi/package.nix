{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-rofi";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-rofi";
    rev = "56485a0035d06c491fb53d26a1f8eb895d0bf42c";
    hash = "sha256-uF/So1d+dx0DXGv5qTkciMMXUKQmi2xB8Emp+QZGAf8=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro
    cp -r etc/skel $out/share/kiro/skel
    # a theme rofi ships itself; by name rofi finds it in its own data dir
    substituteInPlace $out/share/kiro/skel/.config/rofi/config.rasi \
      --replace-fail '@theme "/usr/share/rofi/themes/android_notification.rasi"' '@theme "android_notification"'
    install -Dm644 LICENSE $out/share/licenses/kiro-rofi/LICENSE

    runHook postInstall
  '';

  postFixup = ''
    source ${../skel-no-store-paths.sh}
    skelNoStorePaths $out/share/kiro/skel
  '';

  meta = {
    description = "Kiro's rofi configuration and applets (copied into ~/.config/rofi)";
    homepage = "https://github.com/kirodubes/kiro-rofi";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
