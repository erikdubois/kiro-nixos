{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "kiro-xfce";
  version = "26.12";

  src = fetchFromGitHub {
    owner = "kirodubes";
    repo = "kiro-xfce";
    rev = "964fc1489ae56154f3610ba1bf6407014a20e77f";
    hash = "sha256-5W/F5nEZgBLwTuRfH59OakXEB9Jr1LZbutdyyNDMSQM=";
  };

  dontBuild = true;

  # NixOS has no /usr: configs that end up in the user's home point at the system profile (store paths change
  # with every update), the session and autostart files at this package.
  postPatch = ''
    substituteInPlace $(grep -rlE '/usr/share/(backgrounds/kiro|kiro-xfce)' etc/skel) \
      --replace-quiet /usr/share/backgrounds/kiro /run/current-system/sw/share/backgrounds/kiro \
      --replace-quiet /usr/share/kiro-xfce /run/current-system/sw/share/kiro-xfce
    # keys, as in pkgs/ohmychadwm: NixOS' name for vivaldi, no gnome-screenshot, no keys for Arch-only tools
    deadTools='(archlinux|alacritty|fish|fastfetch|gaming)-tweak-tool|kiro-iso-builder|pamac-manager|alacritty -e claude'
    xfceKeys=etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-keyboard-shortcuts.xml
    sed -i -E -e "/value=\"($deadTools)\"/d" -e 's/"vivaldi-stable"/"vivaldi"/' \
      -e 's/"gnome-screenshot -i"/"xfce4-screenshooter"/' $xfceKeys
    sed -i -E -e "/^  .* ($deadTools)( |\$)/d" -e 's/vivaldi-stable/vivaldi/' \
      -e 's/gnome-screenshot -i/xfce4-screenshooter/' etc/skel/.config/xfce4/keybindings.txt
    if grep -nE "$deadTools|vivaldi-stable|gnome-screenshot" $xfceKeys etc/skel/.config/xfce4/keybindings.txt; then
      echo "keys for tools that do not exist on NixOS are left"
      exit 1
    fi
    # no Claude Code on the ISO: no "Open Claude Here" in Thunar's right-click menu
    thunar=etc/skel/.config/Thunar
    awk 'BEGIN { RS = "</action>\n"; ORS = "" } !/open-claude/ { print $0 RT }' $thunar/uca.xml > uca.new
    mv uca.new $thunar/uca.xml
    sed -i '/uca-action-open-claude/d' $thunar/accels.scm
    if grep -rn claude $thunar; then
      echo "Open Claude Here is left in Thunar"
      exit 1
    fi
    substituteInPlace etc/xdg/autostart/*.desktop --replace-fail /usr/bin/ $out/bin/
    substituteInPlace usr/bin/kiro-xfce-premium-key --replace-fail /usr/share/kiro-xfce $out/share/kiro-xfce
    # the print queue applet runs from the store here, so match it without the /usr prefix
    substituteInPlace usr/bin/kiro-xfce-print-applet-logout \
      --replace-fail "'/usr/share/system-config-printer/applet.py'" "'share/system-config-printer/applet.py'"
    substituteInPlace usr/share/xsessions/kiro-xfce.desktop \
      --replace-fail "Exec=kiro-xfce-session" "Exec=$out/bin/kiro-xfce-session" \
      --replace-fail "TryExec=startxfce4" ""
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/kiro/skel $out/share/kiro-xfce $out/etc/xdg/autostart
    cp -r etc/skel/. $out/share/kiro/skel/
    cp -r usr/share/kiro-xfce/. $out/share/kiro-xfce/
    cp etc/xdg/autostart/*.desktop $out/etc/xdg/autostart/
    # kiro-xfce-hide-upstream-session and its pacman hook are Arch-only
    for f in kiro-xfce-session kiro-xfce-dpms-sleep-15 kiro-xfce-print-applet-logout kiro-xfce-resume-redraw \
      kiro-xfce-premium-key; do
      install -Dm755 usr/bin/$f $out/bin/$f
    done
    install -Dm644 -t $out/share/xsessions usr/share/xsessions/kiro-xfce.desktop
    install -Dm644 LICENSE $out/share/licenses/kiro-xfce/LICENSE

    runHook postInstall
  '';

  passthru.providedSessions = [ "kiro-xfce" ];

  meta = {
    description = "Kiro's XFCE configuration, session entry and session helpers";
    homepage = "https://github.com/kirodubes/kiro-xfce";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
