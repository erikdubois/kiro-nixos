# Turn SSH on, as kiro-enable-ssh (kes) does on Arch. It is off after an installation.
# Installed system: switches on services.openssh in /etc/nixos/configuration.nix and rebuilds, so it stays on. NixOS opens
# the firewall for it. Live ISO: sshd is there already; the live user has no password, which SSH refuses, so it gets one.
config=/etc/nixos/configuration.nix

case "${1:-}" in
"") ;;
-h | --help)
    echo "Usage: kes    Turn SSH on and show the address to connect to."
    exit
    ;;
*)
    echo "Unknown option: $1" >&2
    exit 1
    ;;
esac

if [ "$(id -u)" -ne 0 ]; then
    exec /run/wrappers/bin/sudo "$0" "$@"
fi

user="${SUDO_USER:-<user>}"
if [ -d /iso ] && id -u nixos >/dev/null 2>&1; then
    systemctl start sshd
    echo 'nixos:erik' | chpasswd
    user="nixos"
    note=" (password erik)"
elif systemctl is-active --quiet sshd.service || systemctl is-active --quiet sshd.socket; then
    echo "SSH was already on."
else
    backup=$(mktemp)
    cp "$config" "$backup"
    if grep -qE '^[[:space:]]*services\.openssh\.enable[[:space:]]*=[[:space:]]*true;' "$config"; then
        echo "$config has SSH on already; rebuilding to apply it."
    elif grep -qE '^[[:space:]]*#[[:space:]]*services\.openssh\.enable[[:space:]]*=[[:space:]]*true;' "$config"; then
        sed -i -E '0,/^([[:space:]]*)#[[:space:]]*(services\.openssh\.enable[[:space:]]*=[[:space:]]*true;)/s//\1\2/' "$config"
    else
        echo "Add this line to $config, then run kes again:" >&2
        echo "  services.openssh.enable = true;" >&2
        exit 1
    fi
    rebuild=(nixos-rebuild switch)
    if [ -f /etc/nixos/flake.nix ]; then
        rebuild+=(--flake /etc/nixos)
    fi
    echo "Turning SSH on: ${rebuild[*]}. This takes a minute or two."
    if ! "${rebuild[@]}" || ! systemctl is-active --quiet sshd.service; then
        cat "$backup" >"$config"
        rm "$backup"
        echo "That did not work; $config is as it was. Is there an internet connection?" >&2
        exit 1
    fi
    rm "$backup"
fi

ip_addr=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}') || true
echo "SSH is on: ssh $user@${ip_addr:-<no network>}${note:-}"
