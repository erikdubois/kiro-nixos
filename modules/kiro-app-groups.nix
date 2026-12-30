# The Kiro apps a user can leave out, in the groups the installer's Apps page shows.
# modules/kiro-apps.nix installs all of them except the ids in kiro.apps.exclude. An id is the package's name in
# nixpkgs; it ends up in people's configuration.nix, so do not rename one.
# mb: disk space that comes free when only this app goes.
pkgs:
let
  app = id: name: mb: {
    inherit id name mb;
    package = pkgs.${id};
  };
  # Insync ships a damaged debug file that patchelf in nixpkgs of December 2026 refuses. Remove this when pkgs.insync builds again.
  insync = pkgs.insync.override {
    stdenvNoCC = pkgs.stdenvNoCC // {
      mkDerivation =
        args: pkgs.stdenvNoCC.mkDerivation (args // { preFixup = "find $out -name '*.debug' -delete"; });
    };
  };
in
[
  {
    id = "browsers";
    name = "Web browsers";
    apps = [
      # programs.firefox installs it, see kiro-apps.nix
      (app "firefox" "Firefox" 662 // { package = null; })
      (app "brave" "Brave" 512)
      (app "chromium" "Chromium" 762)
      (app "vivaldi" "Vivaldi" 493)
    ];
  }
  {
    id = "internet";
    name = "Internet";
    apps = [
      (app "spotify" "Spotify" 420)
      (app "shortwave" "Shortwave" 20)
      (app "qbittorrent" "qBittorrent" 34)
      (app "filezilla" "FileZilla" 59)
      (app "insync" "Insync" 425 // { package = insync; })
    ];
  }
  {
    id = "media";
    name = "Video";
    apps = [
      (app "vlc" "VLC" 73)
      (app "obs-studio" "OBS Studio" 791)
      (app "yt-dlp" "yt-dlp" 247)
    ];
  }
  {
    id = "graphics";
    name = "Graphics";
    apps = [
      (app "gimp" "GIMP" 258)
      (app "inkscape" "Inkscape" 324)
      (app "nomacs" "nomacs" 155)
      (app "gpick" "Gpick" 2)
      (app "gcolor3" "Gcolor3" 1)
      (app "xcolor" "xcolor" 1)
    ];
  }
  {
    id = "editors";
    name = "Code editors";
    apps = [
      (app "vscode" "Visual Studio Code" 977)
      (app "sublime4" "Sublime Text" 51)
      (app "meld" "Meld" 5)
    ];
  }
  {
    id = "office";
    name = "Documents";
    apps = [
      (app "evince" "Evince" 14)
      (app "simple-scan" "Simple Scan" 6)
      (app "galculator" "Galculator" 1)
    ];
  }
  {
    id = "virtual";
    name = "Virtual machines";
    apps = [
      (app "virt-manager" "Virtual Machine Manager" 17)
      (app "virt-viewer" "Virt Viewer" 1)
    ];
  }
  {
    id = "backup";
    name = "Backups";
    apps = [ (app "timeshift" "Timeshift" 89) ];
  }
  {
    id = "disks";
    name = "Disk tools";
    apps = [
      (app "gparted" "GParted" 5)
      (app "gnome-disk-utility" "Disks" 40)
      (app "baobab" "Disk Usage Analyzer" 2)
      (
        app "mintstick" "USB Image Writer" 7
        // {
          package = pkgs.callPackage ../pkgs/mintstick/package.nix { };
        }
      )
    ];
  }
  {
    id = "desktop";
    name = "Desktop tools";
    apps = [
      (app "font-manager" "Font Manager" 13)
      (app "menulibre" "MenuLibre" 3)
      (app "catfish" "Catfish" 3)
      (app "seahorse" "Passwords and Keys" 8)
      (app "plank" "Plank" 3)
    ];
  }
  {
    id = "keyboard";
    name = "On-screen keyboard";
    apps = [ (app "onboard" "Onboard" 34) ];
  }
  {
    id = "sysinfo";
    name = "System information";
    apps = [
      (app "hardinfo2" "HardInfo2" 13)
      (app "glances" "Glances" 33)
      (app "hw-probe" "hw-probe" 14)
    ];
  }
  {
    id = "terminal";
    name = "Terminal tools";
    apps = [
      (app "gh" "GitHub CLI" 46)
      (app "rclone" "rclone" 111)
      (app "ripgrep-all" "ripgrep-all" 249)
      (app "tinty" "tinty" 11)
      (app "speedtest-cli" "speedtest-cli" 0)
    ];
  }
  {
    id = "fun";
    name = "Terminal fun";
    apps = [
      (app "cowsay" "cowsay" 0)
      (app "lolcat" "lolcat" 43)
      (app "figlet" "figlet" 6)
      (app "toilet" "toilet" 1)
      (app "pokemon-colorscripts" "pokemon-colorscripts" 45)
    ];
  }
]
