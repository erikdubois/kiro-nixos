# shellcheck shell=bash
# Sourced in postFixup by packages with a skel that is copied into the user's home. Nothing keeps a store path
# in such a copy alive: after an update and a garbage collection the script would not start any more. So undo
# patchShebangs there (NixOS has /usr/bin/env) and refuse any other store path.
skelNoStorePaths() {
    local skel=$1
    grep -rlIZ '^#! */nix/store/' "$skel" |
        xargs -0r sed -i -E '1s@^#! */nix/store/[^/ ]+/bin/([^ ]+)$@#!/usr/bin/env \1@'
    if grep -rnI "$NIX_STORE/" "$skel"; then
        echo "store paths in $skel, which is copied into home folders"
        exit 1
    fi
}
