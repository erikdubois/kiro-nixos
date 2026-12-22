# Update NixOS and Kiro (the menu's Update > Full update): newest nixpkgs and kiro-nixos, then rebuild and switch.
# When the update cannot be built, the old flake.lock comes back, so the next rebuild still uses versions that work.
flake=/etc/nixos
profile=/nix/var/nix/profiles/system

if [ ! -f "$flake/flake.nix" ]; then
    echo "No $flake/flake.nix: rebuilding the system without updating its sources."
    sudo nixos-rebuild switch
    exit
fi

before=$(readlink "$profile")
backup=$(mktemp)
had_lock=false
if [ -f "$flake/flake.lock" ]; then
    cp "$flake/flake.lock" "$backup"
    had_lock=true
fi

finish() {
    # a new system generation means the new versions work, even when a service failed to restart
    if "$had_lock" && [ "$(readlink "$profile")" = "$before" ] && ! cmp -s "$backup" "$flake/flake.lock" &&
        [ "${done_ok:-false}" = false ]; then
        echo "The update failed; your system is unchanged. Putting the old $flake/flake.lock back."
        sudo install -m 644 "$backup" "$flake/flake.lock"
    fi
    rm -f "$backup"
}
trap finish EXIT

sudo nix flake update --flake "$flake"
sudo nixos-rebuild switch --flake "$flake"
done_ok=true
echo
echo "Update done. Reboot when the kernel changed. The previous version stays in the boot menu."
