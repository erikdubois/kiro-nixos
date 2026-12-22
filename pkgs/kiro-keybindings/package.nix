{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  python3,
  qt6,
}:

let
  python = python3.withPackages (ps: [
    ps.pyside6
    ps.weasyprint
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "kiro-keybindings";
  version = "26.12-06";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-keybindings";
    rev = "9d07650d523b58a1275735df09ed24da0707b027";
    hash = "sha256-ptSB5EIn2b4u4DgXYmhwOnioFuKvAWZzY/nNgpqQJno=";
  };

  nativeBuildInputs = [
    makeWrapper
    qt6.wrapQtAppsHook
  ];
  # the QML window imports QtQuick, QtQuick.Controls and QtQuick.Layouts
  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
  ];

  dontBuild = true;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r usr/share/kiro-keybindings $out/share/kiro-keybindings
    install -Dm644 -t $out/share/applications usr/share/applications/kiro-keybindings.desktop
    makeWrapper ${python}/bin/python $out/bin/kiro-keybindings \
      --add-flags $out/share/kiro-keybindings/main.py \
      "''${qtWrapperArgs[@]}"
    install -Dm644 LICENSE $out/share/licenses/kiro-keybindings/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro's keybindings cheatsheet for the running window manager";
    homepage = "https://github.com/kirodubes/kiro-keybindings";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "kiro-keybindings";
  };
}
