{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

# The Kiro login screen (SDDM theme "edu-simplicity"), Qt6 build; NixOS' SDDM greeter is Qt6.
stdenvNoCC.mkDerivation {
  pname = "kiro-sddm-simplicity";
  version = "26.11";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-sddm-simplicity-qt6";
    rev = "b377a4634de8cd6ae5582163115e324661738719";
    hash = "sha256-DmFYHVqCMW9r67TdLQq8B5or/9R/iq3AOM+oxe+dhrg=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/sddm/themes
    cp -r usr/share/sddm/themes/edu-simplicity $out/share/sddm/themes/
    # without QtVersion=6, SDDM looks for the Qt5 greeter, which NixOS does not ship, and falls back to its own theme
    sed -i '/^\[SddmGreeterTheme\]/a QtVersion=6' $out/share/sddm/themes/edu-simplicity/metadata.desktop
    grep -q '^QtVersion=6' $out/share/sddm/themes/edu-simplicity/metadata.desktop
    # Kiro-NixOS's own background
    theme=$out/share/sddm/themes/edu-simplicity
    rm $theme/images/background.jpg
    install -m644 ${./nixos.png} $theme/images/nixos.png
    substituteInPlace $theme/Main.qml $theme/theme.conf --replace-fail images/background.jpg images/nixos.png
    # the login fields, with the "Login failed" bar below them, stay clear of the logo
    substituteInPlace $theme/Main.qml \
      --replace-fail '-(inputPanel.height / 2) : 0' '-(inputPanel.height / 2) : -(parent.height * 0.12)'
    # the open user and session lists get the text size of their box
    substituteInPlace $theme/SimpleControls/ComboBox.qml \
      --replace-fail 'id: itemDelegate' 'id: itemDelegate; font: control.font'
    # wide enough for "Kiro Ohmychadwm"
    substituteInPlace $theme/Main.qml --replace-fail 'width: 200' 'width: 250'
    install -Dm644 LICENSE $out/share/licenses/kiro-sddm-simplicity/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Simplicity SDDM theme with the Kiro-NixOS background (edu-simplicity, Qt6)";
    homepage = "https://github.com/kirodubes/kiro-sddm-simplicity-qt6";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
