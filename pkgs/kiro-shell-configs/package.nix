{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3Minimal,
}:

# Kiro's bash, zsh and fish configs (the Arch packages kiro-bash-config, kiro-zsh-config, kiro-fish-config).
# The skel files are copied into $HOME and outlive store paths, so they point at /run/current-system/sw/share,
# which modules/kiro-dot-files.nix links (environment.pathsToLink).
let
  src =
    repo: rev: hash:
    fetchFromGitHub {
      owner = "kirodubes";
      inherit repo rev hash;
    };
  bash =
    src "kiro-bash-config" "dc769c4351fcf00a7286b287474fc8df6ae13b6f"
      "sha256-mwkmEWS0WTH5XEtFbp7z3A5hFTOcuy4IU9cQn9cHsX8=";
  zsh =
    src "kiro-zsh-config" "4b49fe17b5856e1552859c17aa90e42712213a54"
      "sha256-/LRnYBlL0A+sJj/bNPYEYH/i1+QoAs1WXIdoHKYrE1E=";
  fish =
    src "kiro-fish-config" "deb89d3c5d0d8b339f933c1b2c45636534d546ff"
      "sha256-Ggy8tcoAdO3L7gCrKH8mWeKzn2Kb7T+4nnAzGArJ6B0=";
  sw = "/run/current-system/sw/share";
in
stdenvNoCC.mkDerivation {
  pname = "kiro-shell-configs";
  version = "26.12";

  nativeBuildInputs = [ python3Minimal ];

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    skel=$out/share/kiro/skel
    mkdir -p $skel/.config/fish $out/share/kiro
    # the Arch post_install copies .bashrc-latest to .bashrc
    install -m644 ${bash}/etc/skel/.bashrc-latest $skel/.bashrc
    install -m644 ${zsh}/etc/skel/.zshrc $skel/.zshrc
    install -m644 ${fish}/etc/skel/.config/fish/config.fish $skel/.config/fish/config.fish
    cp -r ${fish}/usr/share/kiro/fish $out/share/kiro/fish
    chmod -R u+w $out/share/kiro

    substituteInPlace $skel/.zshrc \
      --replace-fail "export ZSH=/usr/share/oh-my-zsh/" "export ZSH=${sw}/oh-my-zsh/" \
      --replace-fail /usr/share/zsh/plugins/zsh-syntax-highlighting/ ${sw}/zsh-syntax-highlighting/
    substituteInPlace $skel/.config/fish/config.fish \
      --replace-fail "source /usr/share/kiro/fish/" "source ${sw}/kiro/fish/"
    substituteInPlace $out/share/kiro/fish/kiro-config.fish $out/share/kiro/fish/parts/30-functions.fish \
      --replace-fail /usr/share/kiro/fish/parts ${sw}/kiro/fish/parts

    # pacman and the other Arch tools do not exist here: drop their aliases, add the NixOS ones
    parts=$out/share/kiro/fish/parts
    for f in $skel/.bashrc $skel/.zshrc $parts/30-functions.fish $parts/40-aliases.fish; do
      python3 ${./nixos-aliases.py} $f ${./nixos-aliases.sh}
    done
    # fish-help lists what is in this file
    cat ${./nixos-aliases.sh} >> $parts/40-aliases.fish
    # bash and zsh read them from the system, so an update reaches homes that already have their copy
    install -m644 ${./nixos-aliases.sh} $out/share/kiro/nixos-aliases.sh
    for sh in bash zsh; do
      substituteInPlace $skel/.''${sh}rc --replace-fail "[[ -f ~/.''${sh}rc-personal ]]" \
        "[[ -f ${sw}/kiro/nixos-aliases.sh ]] && . ${sw}/kiro/nixos-aliases.sh
    [[ -f ~/.''${sh}rc-personal ]]"
    done

    runHook postInstall
  '';

  meta = {
    description = "Kiro's bash, zsh and fish configurations";
    homepage = "https://github.com/kirodubes";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
  };
}
