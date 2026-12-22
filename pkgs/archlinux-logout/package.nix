{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  wrapGAppsHook4,
  gobject-introspection,
  gtk4,
  librsvg,
  python3,
  betterlockscreen,
  xdotool,
}:

# Two GTK4 apps in one repo: the logout overlay (Super+X) and the lock screen picker (Super+Ctrl+L).
let
  python = python3.withPackages (ps: [
    ps.pygobject3
    ps.distro
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "archlinux-logout";
  version = "26.12-07";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "archlinux-logout";
    rev = "e6c197c6d852b18ad590eadaf6041ed6f314e680";
    hash = "sha256-OrKJZSbcFvZggsph2XagfBUBZlN8pohnLRdnm4qsw7I=";
  };

  nativeBuildInputs = [
    wrapGAppsHook4
    gobject-introspection
  ];
  buildInputs = [
    gtk4
    librsvg
  ];

  dontBuild = true;
  dontWrapGApps = true;

  postPatch = ''
    # /etc/archlinux-logout.conf is found relative to the app: /usr/share/<app>/../../../etc there, $out/etc here
    substituteInPlace usr/share/archlinux-logout/Functions.py \
      --replace-fail 'Path(__file__).parents[3]' 'Path(__file__).parents[2]' \
      --replace-fail /usr/bin/betterlockscreen ${betterlockscreen}/bin/betterlockscreen
    # store files are read-only and shutil.copy keeps that mode, so the settings could never be saved
    substituteInPlace usr/share/archlinux-logout/{Functions,archlinux-logout}.py \
      --replace-fail 'shutil.copy(' 'shutil.copyfile('
    substituteInPlace usr/share/archlinux-logout/archlinux-logout.py \
      --replace-fail /usr/share/archlinux-betterlockscreen $out/share/archlinux-betterlockscreen
    # The picker shows and saves its wallpaper folder, so it gets the system profile's path (linked by
    # modules/ohmychadwm.nix): a store path changes with every update.
    # The version is read from the script itself, which nixpkgs wraps.
    substituteInPlace usr/share/archlinux-betterlockscreen/Functions.py \
      --replace-fail /usr/share/archlinux-betterlockscreen /run/current-system/sw/share/archlinux-betterlockscreen \
      --replace-fail /usr/share/backgrounds /run/current-system/sw/share/backgrounds \
      --replace-fail '"/usr/bin/betterlockscreen", "/bin/betterlockscreen"' \
        '"${betterlockscreen}/bin/.betterlockscreen-wrapped",'
    substituteInPlace usr/share/applications/*.desktop --replace-fail /usr/bin/ ""
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share $out/etc
    cp -r usr/share/. $out/share/
    cp etc/archlinux-logout.conf $out/etc/
    install -Dm644 LICENSE $out/share/licenses/archlinux-logout/LICENSE

    runHook postInstall
  '';

  # in preFixup, because gappsWrapperArgs is only filled by then
  preFixup = ''
    for app in archlinux-logout archlinux-betterlockscreen; do
      makeWrapper ${python}/bin/python3 $out/bin/$app \
        --add-flags $out/share/$app/$app.py \
        --prefix PATH : ${
          lib.makeBinPath [
            betterlockscreen
            xdotool
          ]
        } \
        "''${gappsWrapperArgs[@]}"
    done
  '';

  meta = {
    description = "Kiro's logout overlay and lock screen picker";
    homepage = "https://github.com/kirodubes/archlinux-logout";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "archlinux-logout";
  };
}
