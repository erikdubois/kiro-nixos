# Packages the installer put on the disk for every new user, such as an app that is not in this repository.
# The installer writes their store paths in /var/lib/kiro/user-packages; at login they are added to the user's own Nix profile, once.
# Not in /etc/nixos: an update could not download them and would stop. A user who removes one does not get it back.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  list = "/var/lib/kiro/user-packages";
in
{
  systemd.user.services.kiro-user-packages = {
    description = "Add the apps from the installer to this user's own profile";
    wantedBy = [ "default.target" ];
    unitConfig = {
      ConditionPathExists = list;
      ConditionUser = "!@system";
    };
    serviceConfig.Type = "oneshot";
    path = [
      config.nix.package
      pkgs.coreutils
      pkgs.gnugrep
    ];
    script = ''
      seen="''${XDG_STATE_HOME:-$HOME/.local/state}/kiro/user-packages"
      mkdir -p "$(dirname "$seen")"
      touch "$seen"
      # nix profile leaves a copy of the whole profile in its temporary folder
      TMPDIR="$(mktemp -d)"
      export TMPDIR
      trap 'rm -rf "$TMPDIR"' EXIT
      while read -r package; do
        if [ ! -e "$package" ] || grep -qxF "$package" "$seen"; then
          continue
        fi
        nix --extra-experimental-features "nix-command flakes" profile add "$package" < /dev/null
        echo "$package" >> "$seen"
      done < ${lib.escapeShellArg list}
    '';
  };
}
