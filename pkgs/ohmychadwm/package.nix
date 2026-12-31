{
  lib,
  stdenv,
  symlinkJoin,
  writeShellApplication,
  fetchFromGitHub,
  makeWrapper,
  runtimeShell,
  pkg-config,
  libx11,
  libxft,
  libxinerama,
  libxrender,
  libxext,
  libxcursor,
  fontconfig,
  freetype,
  imlib2,
  xorgproto,
  gnumake,
  diffutils,
  # runtime tools put on PATH of the session (run.sh, sxhkd and the menus start them)
  acpi,
  alacritty,
  brightnessctl,
  btop,
  dmenu,
  feh,
  git,
  lxappearance,
  maim,
  pamixer,
  polkit_gnome,
  rofi,
  slock,
  sxhkd,
  thunar,
  wget,
  xclip,
  xfce4-notifyd,
  xprop,
  xsetroot,
  # optional tools run.sh starts when present
  fastcompmgr,
  flameshot,
  gvfs,
  networkmanagerapplet,
  numlockx,
  pasystray,
  picom,
  playerctl,
  scrot,
  snixembed,
  udisks2,
  xdg-user-dirs,
  xkeyboard_config,
  xfce4-appfinder,
  xfce4-clipman-plugin,
  xfce4-power-manager,
  # programs the keys, the menu and its scripts call
  fzf,
  gammastep,
  gettext,
  libnotify,
  mesa-demos,
  psmisc,
  pulseaudio,
  simplescreenrecorder,
  util-linux,
  # keybinding and menu tools (PKGBUILD optdepends and the ATT ohmychadwm list)
  arandr,
  pywal16,
  variety,
  xautolock,
  xdotool,
  xfce4-screenshooter,
  xfce4-settings,
  xfce4-taskmanager,
  xfce4-terminal,
  xkill,
  # shell tools the scripts call
  coreutils,
  findutils,
  gawk,
  glib,
  gnugrep,
  gnused,
  hostname,
  procps,
  xrandr,
  # chadwm colour theme name without ".h" (null keeps the repository default)
  theme ? null,
}:

let
  # A game that opens at the size of the screen only loses its border when it goes full screen. fastcompmgr did not
  # notice that and kept showing the picture from before the game had drawn anything.
  fastcompmgr-fixed = fastcompmgr.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./fastcompmgr-border.patch ];
  });

  runtimeDeps = [
    acpi
    alacritty
    brightnessctl
    btop
    dmenu
    feh
    git
    lxappearance
    maim
    pamixer
    polkit_gnome
    rofi
    slock
    sxhkd
    thunar
    wget
    xclip
    xfce4-notifyd
    xprop
    xsetroot
    fastcompmgr-fixed
    flameshot
    gvfs
    networkmanagerapplet
    numlockx
    pasystray
    picom
    playerctl
    scrot
    snixembed
    udisks2
    xdg-user-dirs
    xfce4-appfinder
    xfce4-clipman-plugin
    xfce4-power-manager
    fzf
    gammastep # night light, see nixos-menu.sh
    gettext
    libnotify
    mesa-demos # glxinfo, for ohmychadwm-resume-redraw
    psmisc
    pulseaudio # pactl
    simplescreenrecorder
    util-linux # flock
    arandr
    pywal16
    variety
    xautolock # the menu's auto-lock
    xdotool
    xfce4-screenshooter
    xfce4-settings
    xfce4-taskmanager
    xfce4-terminal
    xkill
    coreutils
    findutils
    gawk
    glib
    gnugrep
    gnused
    hostname
    procps
    xrandr
  ];
  skel = "etc/skel/.config/ohmychadwm";

  # What a user's own build of chadwm and slstatus compiles and links against
  buildLibs = symlinkJoin {
    name = "ohmychadwm-build-libs";
    paths =
      lib.concatMap
        (p: [
          (lib.getDev p)
          (lib.getLib p)
        ])
        [
          libx11
          libxft
          libxinerama
          libxrender
          libxext
          libxcursor
          fontconfig
          freetype
          imlib2
          xorgproto
        ];
  };

  # make for the user's own copy in ~/.config/ohmychadwm (theme, tags, gaps, keyboard layout): the compiler and
  # libraries come from here and "install" goes to ~/.local/bin, so it needs no sudo and no /usr.
  ohmychadwm-make = writeShellApplication {
    name = "ohmychadwm-make";
    runtimeInputs = [
      coreutils
      gnumake
    ];
    text = ''
      case " $* " in
        *" install "*)
          # the new binary uses these libraries; without this root a garbage collection could delete them
          roots="$HOME/.local/state/ohmychadwm/gcroots"
          mkdir -p "$roots"
          nix-store --realise ${buildLibs} --add-root "$roots/$(basename "$PWD")" --indirect >/dev/null
          ;;
      esac
      # libX11 loads libXcursor by name, which only works here when it is linked in: without it no cursor theme
      exec make CC=${stdenv.cc}/bin/cc PREFIX="$HOME/.local" \
        X11INC=${buildLibs}/include FREETYPEINC=${buildLibs}/include/freetype2 \
        X11LIB="${buildLibs}/lib -Wl,-rpath,${buildLibs}/lib -lXcursor" "$@"
    '';
  };

  kiro-nixos-update = writeShellApplication {
    name = "kiro-nixos-update";
    runtimeInputs = [
      coreutils
      diffutils
    ];
    text = builtins.readFile ./kiro-nixos-update.sh;
  };

  # keys of Arch-only tools that have no NixOS version, and of Claude Code, which is not on the ISO
  deadTools = lib.concatStringsSep "|" [
    "archlinux-tweak-tool"
    "alacritty-tweak-tool"
    "fish-tweak-tool"
    "fastfetch-tweak-tool"
    "ohmychadwm-tweak-tool"
    "gaming-tweak-tool"
    "virtual-machine-tweak-tool"
    "kiro-iso-builder"
    "pamac-manager"
    "alacritty -e claude"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ohmychadwm";
  version = "unstable-2026-12-30";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "ohmychadwm";
    rev = "3568aa0b2184623c0fc4e88ba3c5bdf129bcdab7";
    hash = "sha256-RGSq1NhYqvAqRWboxU4eUimZwTYiAYr/btutlJiZhK0=";
  };

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    libx11
    libxft
    libxinerama
    libxrender
    libxext
    libxcursor
    fontconfig
    freetype
    imlib2
  ];

  postPatch = ''
    # -march=native makes the build depend on the build machine's CPU
    substituteInPlace ${skel}/chadwm/config.mk --replace-fail " -march=native" ""

    ${lib.optionalString (theme != null) ''
      sed -i 's|^#include "themes/[^"]*"|#include "themes/${theme}.h"|' ${skel}/chadwm/config.def.h
      grep -q '^#include "themes/${theme}.h"' ${skel}/chadwm/config.def.h
    ''}

    # nixpkgs dropped blueberry; its settings key goes with it
    sed -i '/^gsettings set org.blueberry /d' ${skel}/scripts/run.sh
    substituteInPlace ${skel}/scripts/run.sh \
      --replace-fail 'run blueberry-tray ' 'run blueman-applet ' \
      --replace-fail /usr/lib/xfce4/notifyd/xfce4-notifyd xfce4-notifyd \
      --replace-fail /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 polkit-gnome-authentication-agent-1 \
      --replace-fail 'to restore the config + recompile <<<\n      or:    kiro-skell   to just restore the config' \
        'to restore the config + recompile <<<'

    # own builds go through ohmychadwm-make (above), without sudo
    sed -i -E '/^[[:space:]]*#/! s/(sudo )?\bmake( clean| install|;)/ohmychadwm-make\2/g' \
      ${skel}/chadwm/rebuild.sh ${skel}/slstatus/rebuild.sh
    substituteInPlace etc/skel/.bin/ohmychadwm-keyboard-layout \
      --replace-fail 'make clean && make && sudo make install && make clean )' \
        'ohmychadwm-make clean && ohmychadwm-make && ohmychadwm-make install && ohmychadwm-make clean )' \
      --replace-fail '(needs sudo)' ""

    # the menu: NixOS overrides before the user's own, and the layout switch from PATH
    substituteInPlace ${skel}/menu/ohmychadwm-menu.sh \
      --replace-fail '[[ -f "$USER_EXTENSION" ]] && source "$USER_EXTENSION"' \
        '[[ -f /run/current-system/sw/share/ohmychadwm/nixos-menu.sh ]] && source /run/current-system/sw/share/ohmychadwm/nixos-menu.sh
    [[ -f "$USER_EXTENSION" ]] && source "$USER_EXTENSION"' \
      --replace-fail '\$HOME/.bin/ohmychadwm-keyboard-layout' ohmychadwm-keyboard-layout

    # keys: programs by name instead of /usr/bin, NixOS' name for vivaldi, no gnome-screenshot in nixpkgs,
    # and no keys for tools that do not exist here
    sed -i -E 's#/usr/bin/(pactl|brightnessctl)#\1#g' ${skel}/chadwm/config.def.h ${skel}/chadwm/config.def.h.default
    sed -i -e 's/vivaldi-stable/vivaldi/' -e 's/gnome-screenshot -i/xfce4-screenshooter/' \
      -e 's/#Gnome-Screenshot/#Screenshot/' -e 's/gnome-screenshot (interactive)/xfce4-screenshooter (interactive)/' \
      ${skel}/sxhkd/sxhkdrc ${skel}/keybindings*.txt
    # Ctrl+Alt+H opens Kiro-NixOS Premium, which the ISO gives to every new user, instead of Arch's ohmychadwm-tweak-tool
    sed -i -E '/^ctrl \+ alt \+ h$/{n;s/^([[:space:]]+)ohmychadwm-tweak-tool$/\1kirotux-xfce-premium/}' ${skel}/sxhkd/sxhkdrc
    sed -i 's/^#Ohmychadwm Tweak Tool$/#Kiro-NixOS Premium/' ${skel}/sxhkd/sxhkdrc
    sed -i -E 's/^(  ctrl \+ alt \+ h +)ohmychadwm-tweak-tool$/\1kirotux-xfce-premium/' ${skel}/keybindings*.txt
    if [ "$(grep -hcE '^(  ctrl \+ alt \+ h +|    )kirotux-xfce-premium$' ${skel}/sxhkd/sxhkdrc ${skel}/keybindings*.txt | sort -u)" != 1 ]; then
      echo "Ctrl+Alt+H is not set in every file"
      exit 1
    fi
    awk 'BEGIN { RS = ""; ORS = "\n\n" } !/\n[ \t]+(${deadTools})[ \t]*(\n|$)/' ${skel}/sxhkd/sxhkdrc > sxhkdrc.new
    mv sxhkdrc.new ${skel}/sxhkd/sxhkdrc
    sed -i -E '/^  .* (${deadTools})( |$)/d' ${skel}/keybindings*.txt
    if grep -nE '(${deadTools}|vivaldi-stable|gnome-screenshot)' ${skel}/sxhkd/sxhkdrc ${skel}/keybindings*.txt; then
      echo "keys for tools that do not exist on NixOS are left"
      exit 1
    fi
  '';

  buildPhase = ''
    runHook preBuild
    # -lXcursor: see ohmychadwm-make
    for dir in chadwm slstatus; do
      make -C ${skel}/$dir \
        PREFIX=$out \
        X11INC=${libx11.dev}/include \
        X11LIB="${libx11}/lib -lXcursor" \
        FREETYPEINC=${freetype.dev}/include/freetype2
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 ${skel}/chadwm/ohmychadwm $out/bin/ohmychadwm
    install -Dm755 ${skel}/slstatus/slstatus $out/bin/slstatus

    mkdir -p $out/share/ohmychadwm/skel
    cp -r ${skel} $out/share/ohmychadwm/skel/ohmychadwm
    cd $out/share/ohmychadwm/skel/ohmychadwm
    find . -name '*.o' -delete
    rm -rf .ruff_cache chadwm/config.h chadwm/ohmychadwm slstatus/config.h slstatus/slstatus
    cd "$NIX_BUILD_TOP/$sourceRoot"

    # the user copy is made from the read-only store, so it must be made writable;
    # plain cp -r keeps the execute bits of run.sh and the other scripts
    cat > $out/bin/exec-ohmychadwm <<'SCRIPT'
    #!/bin/sh
    cd ~
    if [ ! -d "$HOME/.config/ohmychadwm" ]; then
        mkdir -p "$HOME/.config"
        cp -r @out@/share/ohmychadwm/skel/ohmychadwm "$HOME/.config/ohmychadwm"
        chmod -R u+w "$HOME/.config/ohmychadwm"
    fi
    # The user's own builds (ohmychadwm-make) win over the packaged ones, unless one cannot start any more:
    # -v only prints the version, 126 and up means it did not run (missing library or loader, crash).
    for name in ohmychadwm slstatus; do
        own="$HOME/.local/bin/$name"
        [ -e "$own" ] || continue
        "$own" -v >/dev/null 2>&1
        [ $? -lt 126 ] || mv -f "$own" "$own.broken"
    done
    PATH="$HOME/.local/bin:$PATH"
    export PATH
    # picom on NVIDIA stays black after waking from sleep
    ohmychadwm-resume-redraw &
    exec "$HOME/.config/ohmychadwm/scripts/run.sh"
    SCRIPT
    chmod 755 $out/bin/exec-ohmychadwm
    substituteInPlace $out/bin/exec-ohmychadwm --subst-var out

    # rebuild: recompile the user's config, after restoring the packaged one when asked
    cat > $out/bin/rebuild <<'SCRIPT'
    #!/bin/sh
    config="$HOME/.config/ohmychadwm"
    printf 'Restore the packaged ohmychadwm config first? Yours is kept as a backup. [y/N] '
    read -r answer
    case "$answer" in
        [Yy]*)
            [ ! -e "$config" ] || mv "$config" "$config.$(date +%Y%m%d-%H%M%S)" || exit 1
            mkdir -p "$HOME/.config"
            cp -r @out@/share/ohmychadwm/skel/ohmychadwm "$config" && chmod -R u+w "$config" || exit 1
            ;;
    esac
    cd "$config/chadwm" || exit 1
    exec ./rebuild.sh
    SCRIPT
    chmod 755 $out/bin/rebuild
    substituteInPlace $out/bin/rebuild --subst-var out

    install -Dm755 -t $out/bin etc/skel/.bin/ohmychadwm-keyboard-layout
    install -Dm644 ${./nixos-menu.sh} $out/share/ohmychadwm/nixos-menu.sh
    substituteInPlace $out/share/ohmychadwm/nixos-menu.sh --replace-fail @xkeyboard_config@ ${xkeyboard_config}
    ln -s ${ohmychadwm-make}/bin/ohmychadwm-make ${kiro-nixos-update}/bin/kiro-nixos-update $out/bin/

    install -Dm644 usr/share/xsessions/ohmychadwm.desktop $out/share/xsessions/ohmychadwm.desktop
    substituteInPlace $out/share/xsessions/ohmychadwm.desktop \
      --replace-fail /usr/bin/exec-ohmychadwm $out/bin/exec-ohmychadwm

    # run.sh starts these two by name: it is copied to the home folder, so it cannot hold their store paths
    mkdir -p $out/libexec/ohmychadwm
    ln -s ${xfce4-notifyd}/lib/xfce4/notifyd/xfce4-notifyd \
      ${polkit_gnome}/libexec/polkit-gnome-authentication-agent-1 $out/libexec/ohmychadwm/
    # pasystray keeps its own logo instead of the speaker when it starts before there is a sound output. run.sh waits for that
    # itself since 2026-12-30; this stays for the copies in people's home folders that call it
    cat > $out/libexec/ohmychadwm/ohmychadwm-sound-icon <<'EOF'
    #!${runtimeShell}
    # at most 15 seconds, for a computer without sound
    for _ in {1..60}; do
        case "$(pactl get-default-sink 2>/dev/null)" in
            "" | auto_null | @DEFAULT_SINK@) sleep 0.25 ;;
            *) pactl get-sink-volume @DEFAULT_SINK@ >/dev/null 2>&1 && break || sleep 0.25 ;;
        esac
    done
    exec pasystray
    EOF
    chmod +x $out/libexec/ohmychadwm/ohmychadwm-sound-icon
    install -Dm755 -t $out/libexec/ohmychadwm usr/bin/ohmychadwm-resume-redraw
    wrapProgram $out/bin/exec-ohmychadwm \
      --prefix PATH : ${lib.makeBinPath runtimeDeps}:$out/bin:$out/libexec/ohmychadwm

    runHook postInstall
  '';

  postFixup = ''
    source ${../skel-no-store-paths.sh}
    skelNoStorePaths $out/share/ohmychadwm/skel
  '';

  passthru.providedSessions = [ "ohmychadwm" ];
  passthru.runtimeDeps = runtimeDeps;

  meta = {
    description = "Kiro's ohmychadwm: chadwm window manager with the slstatus bar and the Kiro session config";
    homepage = "https://github.com/kirodubes/ohmychadwm";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "ohmychadwm";
  };
})
