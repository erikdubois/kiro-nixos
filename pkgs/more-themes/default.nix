# Themes that nixpkgs does not have, or only in other colours. Built from the projects of their makers.
# GTK: colloid-gtk-*, fluent-gtk-green, vimix-gtk-*, layan-gtk, material-palenight-gtk
# Icons: colloid-icons-*, fluent-icons-green. Both in one: gruvbox-material, tokyonight. Mouse pointers: bibata-modern-pink, capitaine-cursors-light, ...
{
  lib,
  stdenvNoCC,
  runCommandLocal,
  fetchFromGitHub,
  fetchurl,
  jdupes,
  sassc,
  colloid-gtk-theme,
  colloid-icon-theme,
  fluent-gtk-theme,
  fluent-icon-theme,
  tokyonight-gtk-theme,
  capitaine-cursors,
  graphite-cursors,
}:

let
  # the same theme in one colour set: Colloid-Dark-Nord, Colloid-Light-Nord, ...
  colloidGtk =
    tweak: themes:
    colloid-gtk-theme.override {
      themeVariants = themes;
      tweaks = [ tweak ];
    };

  # a theme that installs itself with its own install.sh
  fromInstaller =
    {
      pname,
      version,
      src,
      folder ? ".",
      args,
      links ? "",
      description,
      homepage,
    }:
    stdenvNoCC.mkDerivation {
      inherit pname version src;
      nativeBuildInputs = [
        jdupes
        sassc
      ];
      postPatch = ''
        patchShebangs .
      '';
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/themes
        (cd ${folder} && name= HOME="$TMPDIR" ./install.sh ${args} --dest $out/share/themes)
        jdupes --quiet --link-soft --recurse $out/share
        ${links}
        runHook postInstall
      '';
      meta = {
        inherit description homepage;
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };

  vimix =
    colour:
    fromInstaller {
      pname = "vimix-gtk-${colour}";
      version = "2025-07-27";
      src = fetchFromGitHub {
        owner = "vinceliuice";
        repo = "Vimix-gtk-themes";
        rev = "c11aca86854dcf9e33892c59aef4f296d985bb60";
        hash = "sha256-usJ+IDGNuIxTuz160O3dTvrQ0BK/yYmF/IjZYm2NVuc=";
      };
      args = "--theme ${colour}";
      description = "Vimix GTK theme, ${colour}";
      homepage = "https://github.com/vinceliuice/Vimix-gtk-themes";
    };

  # folders that are ready to use, in the project itself
  cursors =
    {
      pname,
      version,
      src,
      folder,
      name,
      homepage,
    }:
    stdenvNoCC.mkDerivation {
      inherit pname version src;
      dontFixup = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/icons
        cp -r ${folder} $out/share/icons/${name}
        runHook postInstall
      '';
      meta = {
        inherit homepage;
        description = "${name} mouse pointers";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };

  # Arch calls these pointers by another name; links, because the looks in our apps know the Arch names
  renamed =
    pname: package: names:
    runCommandLocal pname { inherit (package) meta; } ''
      mkdir -p $out/share/icons
      ${lib.concatStrings (
        lib.mapAttrsToList (to: from: ''
          ln -s ${package}/share/icons/${from} $out/share/icons/${to}
          test -d $out/share/icons/${to}/cursors
        '') names
      )}
    '';

  bibata =
    {
      name,
      repo,
      version,
      hash,
    }:
    lib.nameValuePair (lib.toLower name) (
      stdenvNoCC.mkDerivation {
        pname = lib.toLower name;
        inherit version;
        src = fetchurl {
          url = "https://github.com/ful1e5/${repo}/releases/download/v${version}/${name}.tar.gz";
          inherit hash;
        };
        sourceRoot = ".";
        dontFixup = true;
        installPhase = ''
          runHook preInstall
          mkdir -p $out/share/icons
          cp -r ${name} $out/share/icons/
          runHook postInstall
        '';
        meta = {
          description = "${name} mouse pointers";
          homepage = "https://github.com/ful1e5/${repo}";
          license = lib.licenses.gpl3Only;
          platforms = lib.platforms.linux;
        };
      }
    );
  bibataExtra =
    lib.mapAttrsToList
      (
        colour: hash:
        bibata {
          name = "Bibata-${colour}";
          repo = "Bibata_Extra_Cursor";
          version = "1.0.1";
          inherit hash;
        }
      )
      {
        Modern-DarkRed = "sha256-ipHLsh/Rxw3feTEh2dvmIp/jserDarh2uys2/tuTQyo=";
        Modern-DodgerBlue = "sha256-3tWUqY+OtXe4rjCDdyHlCfIupo/brbNxFx0wIAiFVt0=";
        Modern-Pink = "sha256-+yfVCnEYPi6GbKkpyoi4TiGGLMQKipMlziEY9x2btlc=";
        Modern-Turquoise = "sha256-RTGeW6wtj1OKpzBcp7cjIiB/xAVrNsh8IUc4aVJvJho=";
        Original-DarkRed = "sha256-lMOzKj+jiWalrk6VcBjdo3o9nTO63xQfYYUCgDqlUok=";
        Original-DodgerBlue = "sha256-J91fD9+TZkbpjddneeX13Wzi1QZF19YiI9b6tk77s6E=";
        Original-Pink = "sha256-E6gryEs22LqwKOaKKULfhDRxVDCSq9JoxcIvbywSmtA=";
        Original-Turquoise = "sha256-9K1DNcWDKGjJ2/mZqgPDUxo9z0fm5WTuh6MJ/DhRK6w=";
      };
  # these two move, so they are large
  bibataRainbow =
    lib.mapAttrsToList
      (
        shape: hash:
        bibata {
          name = "Bibata-Rainbow-${shape}";
          repo = "Bibata_Cursor_Rainbow";
          version = "1.1.2";
          inherit hash;
        }
      )
      {
        Modern = "sha256-uwjLgMSexsvxRcebAt36WkkQw2aVIJ+t/zai0iHMK5A=";
        Original = "sha256-h5D4MbrWeUIClognV6f8QQSETFXI2LOGKxBjGog51hE=";
      };
in
lib.listToAttrs (bibataExtra ++ bibataRainbow)
// {
  colloid-gtk-catppuccin = colloidGtk "catppuccin" [ "default" ];
  colloid-gtk-dracula = colloidGtk "dracula" [ "default" ];
  colloid-gtk-everforest = colloidGtk "everforest" [ "default" ];
  colloid-gtk-gruvbox = colloidGtk "gruvbox" [ "default" ];
  colloid-gtk-nord = colloidGtk "nord" [ "default" ];
  colloid-gtk-green-gruvbox = colloidGtk "gruvbox" [ "green" ];
  colloid-gtk-grey-nord = colloidGtk "nord" [ "grey" ];
  fluent-gtk-green = fluent-gtk-theme.override { themeVariants = [ "green" ]; };

  vimix-gtk-amethyst = vimix "amethyst";
  vimix-gtk-beryl = vimix "beryl";
  vimix-gtk-doder = vimix "doder";
  layan-gtk = fromInstaller {
    pname = "layan-gtk";
    version = "2026-01-31";
    src = fetchFromGitHub {
      owner = "vinceliuice";
      repo = "Layan-gtk-theme";
      rev = "745bf9ad74ddd2540c8917965c1130ffedeff5a3";
      hash = "sha256-8YxCmXA0p/HNUK19KO3IAzDF2Rr24b0BDlbLOc70EFU=";
    };
    args = "";
    description = "Layan GTK theme";
    homepage = "https://github.com/vinceliuice/Layan-gtk-theme";
  };
  material-palenight-gtk = fromInstaller {
    pname = "material-palenight-gtk";
    version = "0-unstable-55f4639";
    src = fetchFromGitHub {
      owner = "Fausto-Korpsvart";
      repo = "Material-GTK-Themes";
      rev = "55f4639ad6a9128f885305a60d230c5842711259";
      hash = "sha256-ZFJdFJ9RGCYFwbVpiEDxUP1ZlHSJWd+QwQQXxQQbiJQ=";
    };
    folder = "themes";
    args = "--name Material-Border --color dark --tweaks palenight outline";
    # the name of the Arch package, which the looks in our apps know
    links = "ln -s Material-Border-Dark-Palenight $out/share/themes/Material-Palenight-Border";
    description = "Material GTK theme in the Palenight colours, with a line around the windows";
    homepage = "https://github.com/Fausto-Korpsvart/Material-GTK-Themes";
  };
  # GTK theme and icons together
  gruvbox-material = stdenvNoCC.mkDerivation {
    pname = "gruvbox-material";
    version = "0-unstable-bb306ae";
    src = fetchFromGitHub {
      owner = "sainnhe";
      repo = "gruvbox-material-gtk";
      rev = "bb306ae972273cbfcbf78f8b772662e8b0678d82";
      hash = "sha256-F3jVvibeov/3ZlIu+m0SmNsX6l1UwunTFKy+CnAOwok=";
    };
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share
      cp -r themes icons $out/share/
      runHook postInstall
    '';
    meta = {
      description = "Gruvbox Material GTK theme and icons";
      homepage = "https://github.com/sainnhe/gruvbox-material-gtk";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
    };
  };

  colloid-icons-green = colloid-icon-theme.override { colorVariants = [ "green" ]; };
  colloid-icons-grey = colloid-icon-theme.override { colorVariants = [ "grey" ]; };
  fluent-icons-green = fluent-icon-theme.override { colorVariants = [ "green" ]; };
  # GTK theme and icons together
  tokyonight = tokyonight-gtk-theme.override {
    colorVariants = [ "dark" ];
    iconVariants = [ "Dark" ];
  };

  capitaine-cursors-light = renamed "capitaine-cursors-light" capitaine-cursors {
    capitaine-cursors-light = "capitaine-cursors-white";
  };
  graphite-cursors-all = renamed "graphite-cursors-all" graphite-cursors {
    Graphite-dark-cursors = "graphite-dark";
    Graphite-light-cursors = "graphite-light";
    Graphite-dark-nord-cursors = "graphite-dark-nord";
    Graphite-light-nord-cursors = "graphite-light-nord";
  };
  fluent-cursors = cursors {
    pname = "fluent-cursors";
    inherit (fluent-icon-theme) version src;
    folder = "cursors/dist";
    name = "Fluent-cursors";
    homepage = "https://github.com/vinceliuice/Fluent-icon-theme/tree/master/cursors";
  };
  fluent-dark-cursors = cursors {
    pname = "fluent-dark-cursors";
    inherit (fluent-icon-theme) version src;
    folder = "cursors/dist-dark";
    name = "Fluent-dark-cursors";
    homepage = "https://github.com/vinceliuice/Fluent-icon-theme/tree/master/cursors";
  };
  sweet-cursors = cursors {
    pname = "sweet-cursors";
    version = "2026-11-06";
    src = fetchFromGitHub {
      owner = "EliverLara";
      repo = "Sweet";
      rev = "75a5441dc6b982d8b7e60d290e94f9896b56b67b";
      hash = "sha256-xz/OP+Mpq1e8kfWxI32bR1NEI8BcIuFXh9RtjyehGwI=";
    };
    folder = "kde/cursors/Sweet-cursors";
    name = "Sweet-cursors";
    homepage = "https://github.com/EliverLara/Sweet";
  };
  mcmojave-cursors = cursors {
    pname = "mcmojave-cursors";
    version = "2021-02-24";
    src = fetchFromGitHub {
      owner = "vinceliuice";
      repo = "McMojave-cursors";
      rev = "7d0bfc1f91028191cdc220b87fd335a235ee4439";
      hash = "sha256-4YqSucpxA7jsuJ9aADjJfKRPgPR89oq2l0T1N28+GV0=";
    };
    folder = "dist";
    name = "mcmojave-cursors";
    homepage = "https://github.com/vinceliuice/McMojave-cursors";
  };
}
