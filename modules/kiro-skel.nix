# Copies the Kiro skel into a user's home. NixOS does not copy /etc/skel into new homes, so the X session start
# does it, once per package: each skel package gets a marker in ~/.config/kiro/seeded/, so a package added later
# is still seeded for existing users, and files a user deleted do not come back.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kiro.skel;
  # --update=none keeps every file the user already has; the store copy is read-only, so make the copies writable
  seed = pkgs.writeShellScript "kiro-skel-seed" ''
    seeded="$HOME/.config/kiro/seeded"
    mkdir -p "$seeded"
    # a first login on a console or over SSH makes fish write its own empty config.fish, which would keep Kiro's out
    fish="$HOME/.config/fish/config.fish"
    if [ ! -e "$seeded/kiro-shell-configs" ] && [ -f "$fish" ] &&
      [ "$(grep -vE '^[[:space:]]*(#|$)' "$fish" | tr -d '[:space:]')" = "ifstatusis-interactiveend" ]; then
      rm "$fish"
    fi
    ${lib.concatMapStrings (p: ''
      if [ ! -e "$seeded/${lib.getName p}" ]; then
        cp -r --update=none ${p}/share/kiro/skel/. "$HOME"/
        (cd ${p}/share/kiro/skel && find . -print0) | (cd "$HOME" && xargs -0 chmod u+w)
        touch "$seeded/${lib.getName p}"
      fi
    '') cfg.packages}
  '';
in
{
  options.kiro.skel.packages = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    description = "Packages whose share/kiro/skel is copied into each user's home at the first X login.";
  };

  config = lib.mkIf (cfg.packages != [ ]) {
    environment.systemPackages = cfg.packages;
    # stable paths for configs that point at shared files after the copy (store paths change with every update)
    environment.pathsToLink = [ "/share/kiro" ];
    services.xserver.displayManager.sessionCommands = "${seed}";
  };
}
