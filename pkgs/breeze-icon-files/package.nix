{
  lib,
  runCommand,
  kdePackages,
}:

# The icons of breeze-icons without its library: that one needs Qt, 430 MB more for an icon theme that only falls back to breeze.
runCommand "breeze-icon-files-${kdePackages.breeze-icons.version}"
  {
    meta = {
      description = "Breeze icon themes, icons only";
      homepage = "https://invent.kde.org/frameworks/breeze-icons";
      license = lib.licenses.lgpl3Plus;
      platforms = lib.platforms.all;
    };
  }
  ''
    mkdir -p $out/share/icons
    cp -r ${kdePackages.breeze-icons}/share/icons/{breeze,breeze-dark} $out/share/icons/
  ''
