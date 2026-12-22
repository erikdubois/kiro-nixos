{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  alsa-utils,
  bash,
  coreutils,
  ethtool,
  iw,
}:

# The system tuning of Kiro's kiro-system-files (sysctl, modprobe, systemd drop-ins, tmpfiles, udev rules),
# unchanged except for store paths. modules/kiro-system.nix links the files where NixOS reads them.
# The Arch tools in usr/local/bin (pacman, mirrors, AUR) are left out.
stdenvNoCC.mkDerivation {
  pname = "kiro-system-files";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-system-files";
    rev = "f2547ea332f849f6fe10b673447ca66447de81e4";
    hash = "sha256-5PILXOswmRuoNS4yZ1FC6ZIqR/MjVbctAyCyJ6xDCd0=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/etc/systemd $out/lib/tmpfiles.d $out/lib/udev/rules.d
    cp -r etc/sysctl.d etc/modprobe.d $out/etc/
    for d in coredump journald oomd system user; do
      cp -r etc/systemd/$d.conf.d $out/etc/systemd/
    done
    cp etc/tmpfiles.d/*.conf $out/lib/tmpfiles.d/
    cp etc/udev/rules.d/*.rules $out/lib/udev/rules.d/

    # NixOS has no /bin/false; the core dump pipe needs a real program
    substituteInPlace $out/etc/sysctl.d/99-kiro-optimizations.conf \
      --replace-fail "|/bin/false" "|${coreutils}/bin/false"
    # two passes: a store path itself ends in /bin/bash, so it must not be matched again
    sed -i \
      -e 's#/usr/bin/ethtool#@ethtool@#g' -e 's#/usr/bin/iw#@iw@#g' -e 's#/usr/bin/alsactl#@alsactl@#g' \
      -e 's#/usr/bin/bash#@bash@#g' -e 's#/bin/bash#@bash@#g' -e 's#/bin/sh#@sh@#g' \
      $out/lib/udev/rules.d/*.rules
    sed -i \
      -e 's#@ethtool@#${ethtool}/bin/ethtool#g' -e 's#@iw@#${iw}/bin/iw#g' \
      -e 's#@alsactl@#${alsa-utils}/bin/alsactl#g' -e 's#@bash@#${bash}/bin/bash#g' \
      -e 's#@sh@#${bash}/bin/sh#g' \
      $out/lib/udev/rules.d/*.rules
    if grep -n '/usr/\|"/bin/\| /bin/' $out/lib/udev/rules.d/*.rules | grep -v ':[[:space:]]*#'; then
      echo "unpatched FHS path in a udev rule" >&2
      exit 1
    fi

    install -Dm644 LICENSE $out/share/licenses/kiro-system-files/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Kiro system tuning: sysctl, modprobe, systemd, tmpfiles and udev settings";
    homepage = "https://github.com/kirodubes/kiro-system-files";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
