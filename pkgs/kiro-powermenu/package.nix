{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

# The menu itself lives in the user's ~/.config/powermenu (copied from the skel); kiro-powermenu starts it.
stdenvNoCC.mkDerivation {
  pname = "kiro-powermenu";
  version = "26.11";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-powermenu";
    rev = "defc76fdcd487fa2af7a8af3d06fe2124a0e1600";
    hash = "sha256-OxMt94oKAVe8LHeYQULM16ueA3ILImii2B/ywhz7k1w=";
  };

  dontBuild = true;

  # nixpkgs has no i3lock-fancy-dualmonitor; i3lock-fancy (installed by modules/ohmychadwm.nix) covers every screen
  postPatch = ''
    substituteInPlace etc/skel/.config/powermenu/powermenu.sh \
      --replace-fail 'resolve_lock_cmd i3lock-fancy-dualmonitor' 'resolve_lock_cmd i3lock-fancy'
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro
    cp -r etc/skel $out/share/kiro/skel
    install -Dm755 -t $out/bin usr/local/bin/kiro-powermenu usr/local/bin/edu-powermenu
    install -Dm644 LICENSE $out/share/licenses/kiro-powermenu/LICENSE

    runHook postInstall
  '';

  postFixup = ''
    source ${../skel-no-store-paths.sh}
    skelNoStorePaths $out/share/kiro/skel
  '';

  meta = {
    description = "Kiro's rofi power menu (lock, logout, suspend, reboot, shutdown)";
    homepage = "https://github.com/kirodubes/kiro-powermenu";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "kiro-powermenu";
  };
}
