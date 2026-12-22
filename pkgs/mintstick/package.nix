{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  wrapGAppsHook3,
  gobject-introspection,
  gtk3,
  polkit,
  udisks,
  xapp,
  coreutils,
  util-linux,
  parted,
  dosfstools,
  exfatprogs,
  e2fsprogs,
  ntfs3g,
  cdrkit,
  gnupg,
}:

let
  pythonEnv = python3.withPackages (ps: [
    ps.pygobject3
    ps.pyparted
    ps.python-gnupg
    ps.python-xapp
    ps.requests
    ps.unidecode
  ]);

  # Tools the writer, formatter and verifier call by name. pkexec clears the environment,
  # so the root helpers get this PATH from their own wrappers.
  runtimePath = lib.makeBinPath [
    coreutils
    util-linux
    parted
    dosfstools
    exfatprogs
    e2fsprogs
    ntfs3g
    cdrkit
    gnupg
  ];
in
stdenv.mkDerivation {
  pname = "mintstick";
  version = "1.7.2";

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "mintstick";
    rev = "0943e6c688dc064c108b3d7a2cfda6bee0525c9e";
    hash = "sha256-brNighFtjqiBsqOLRisJ8PARrWaWZFxXS/TlfdU9ig8=";
  };

  nativeBuildInputs = [
    wrapGAppsHook3
    gobject-introspection
  ];

  buildInputs = [
    gtk3
    polkit
    udisks
    xapp
  ];

  dontBuild = true;

  # Upstream installs to /usr (debian/install); point every path at the store instead.
  # The polkit policies must name the exact helper path that pkexec runs.
  postPatch = ''
    substituteInPlace mintstick mint-iso-verify \
      --replace-fail 'DIR=/usr/lib/mintstick' "DIR=$out/lib/mintstick" \
      --replace-fail '$DIR/' 'exec ${pythonEnv}/bin/python3 $DIR/'
    substituteInPlace bin/mint-stick-write bin/mint-stick-format \
      --replace-fail 'exec python3' 'exec ${pythonEnv}/bin/python3' \
      --replace-fail '/usr/lib/mintstick' "$out/lib/mintstick"
    substituteInPlace lib/raw_write.py lib/raw_format.py \
      --replace-fail '/usr/lib/mintstick' "$out/lib/mintstick"
    substituteInPlace lib/mintstick.py lib/verify.py \
      --replace-fail '/usr/share/mintstick' "$out/share/mintstick"
    substituteInPlace lib/mintstick.py \
      --replace-fail '/usr/bin/mint-stick' "$out/bin/mint-stick"
    substituteInPlace share/polkit/*.policy \
      --replace-fail '/usr/bin/mint-stick' "$out/bin/mint-stick"
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/lib/mintstick lib/*.py
    install -Dm644 -t $out/share/mintstick share/mintstick/*
    install -Dm644 -t $out/share/applications share/applications/mintstick.desktop share/applications/mintstick-format.desktop
    install -Dm644 -t $out/share/polkit-1/actions share/polkit/*.policy
    cp -r share/icons $out/share/icons
    install -Dm755 -t $out/bin mintstick mint-iso-verify bin/mint-stick-write bin/mint-stick-format
    install -Dm644 debian/mintstick.1 $out/share/man/man1/mintstick.1

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : "$out/bin:${runtimePath}")
  '';

  meta = {
    description = "Linux Mint tool to write .img and .iso files to USB sticks and format them";
    homepage = "https://github.com/linuxmint/mintstick";
    license = lib.licenses.gpl2Plus;
    mainProgram = "mintstick";
    platforms = lib.platforms.linux;
  };
}
