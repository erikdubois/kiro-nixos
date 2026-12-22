{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "plymouth-theme-kiro-logo";
  version = "26.09";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "plymouth-theme-kiro-logo";
    rev = "7ba97af02ee42a29ee7ab7f7544429ee9aa1ae38";
    hash = "sha256-lms535ZLTEsdJ6Xt4E78ipA85V+00t+2yfPQDuXC7CA=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/plymouth/themes
    cp -r usr/share/plymouth/themes/kiro-logo $out/share/plymouth/themes/
    substituteInPlace $out/share/plymouth/themes/kiro-logo/kiro-logo.plymouth \
      --replace-fail /usr/share/plymouth/themes $out/share/plymouth/themes
    install -Dm644 LICENSE $out/share/licenses/plymouth-theme-kiro-logo/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro logo boot splash for Plymouth";
    homepage = "https://github.com/kirodubes/plymouth-theme-kiro-logo";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
