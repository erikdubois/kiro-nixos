{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  vala,
  gettext,
  wrapGAppsHook3,
  desktop-file-utils,
  bamf,
  dconf,
  glib,
  gnome-menus,
  gtk3,
  libcanberra,
  libdbusmenu-gtk3,
  libgee,
  libwnck,
  libxfixes,
  libxi,
  libxtst,
  pango,
}:

# The dock Kiro uses on Arch; nixpkgs has the older plank. Same program name, so only one of the two can be installed.
stdenv.mkDerivation {
  pname = "plank-reloaded";
  version = "0.11.179-unstable-2026-12-30";

  src = fetchFromGitHub {
    owner = "zquestz";
    repo = "plank-reloaded";
    rev = "a17b1f395d2ed8087d8863fc2b4ca2a27cec29c2";
    hash = "sha256-bma4XBAm1EwTLCJqJO2Xb4K3NKmkS+HCwu4OdCuQsLs=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    gettext
    glib
    desktop-file-utils
    wrapGAppsHook3
  ];
  buildInputs = [
    bamf
    dconf
    glib
    gnome-menus
    gtk3
    libcanberra
    libdbusmenu-gtk3
    libgee
    libwnck
    libxfixes
    libxi
    libxtst
    pango
  ];
  mesonFlags = [
    (lib.mesonBool "production-release" true)
    (lib.mesonBool "enable-apport" false)
  ];

  # The usual wrapper renames the program to .plank-wrapped; programs that look for a running "plank" would not find it
  dontWrapGApps = true;
  postFixup = ''
    mkdir -p $out/libexec
    mv $out/bin/plank $out/libexec/plank
    makeWrapper $out/libexec/plank $out/bin/plank "''${gappsWrapperArgs[@]}"
  '';

  meta = {
    description = "Simple dock for X11, a continued Plank";
    homepage = "https://github.com/zquestz/plank-reloaded";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "plank";
  };
}
