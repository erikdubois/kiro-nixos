# shellcheck shell=bash
# NixOS overrides for ohmychadwm-menu, sourced by the menu just before the user's menu-extension.sh (which can
# still override everything here). It is read from the system profile, not copied to the home folder, so updates
# reach every user. Only what assumes Arch is replaced: pacman/yay/pamac, localectl and timedatectl.

# "Reset to default" takes the packaged config; NixOS has no /etc/skel
export OHMYCHADWM_SKEL="${OHMYCHADWM_SKEL:-/run/current-system/sw/share/ohmychadwm/skel/ohmychadwm}"

_nixos_add_app() {
    notify-send -u critical "ohmychadwm" "$1 is not installed. Add it to /etc/nixos/configuration.nix, then run Update."
}

_nixos_apps_hint() {
    present_terminal "printf '  %s\n' \
        'NixOS installs and removes apps through its configuration file:' '' \
        '  1. sudo nano /etc/nixos/configuration.nix' \
        '  2. add the app to (or remove it from) environment.systemPackages' \
        '  3. sudo nixos-rebuild switch' '' \
        'Find app names on https://search.nixos.org/packages'"
}

install()     { _nixos_add_app "$1"; }
aur_install() { _nixos_add_app "$1"; }
remove_pkg()  { _nixos_apps_hint; }

_ensure_installed() {
    command -v "$1" &>/dev/null && return 0
    _nixos_add_app "$1"
    return 1
}

show_install_menu()        { _nixos_apps_hint; }
show_install_ai_menu()     { _nixos_apps_hint; }
show_install_gaming_menu() { _nixos_apps_hint; }
show_remove_menu()         { _nixos_apps_hint; }

show_update_menu() {
    while true; do
        case $(pick "$(_t "Update")" \
                full     "$(_t "Full update")" \
                process  "$(_t "Process")" \
                hardware "$(_t "Hardware")") in
            full)     present_terminal "kiro-nixos-update"; return 0 ;;
            process)  show_restart_process_menu  || continue; return 0 ;;
            hardware) show_restart_hardware_menu || continue; return 0 ;;
            *)        return 1 ;;
        esac
    done
}

# localectl can neither list nor write the layouts on NixOS
show_keyboard_menu() {
    local layout
    # lines such as "  be              Belgian"
    layout=$(awk '/^!/ { on = ($2 == "layout"); next } on && NF { code = $1; $1 = ""; printf "%-6s%s\n", code, $0 }' \
        @xkeyboard_config@/share/X11/xkb/rules/base.lst |
        rofi -dmenu -i -p "$(_t "Keyboard")" -width "$MENU_WIDTH" 2>/dev/null) || return 1
    layout=${layout%% *}
    [[ -z "$layout" ]] && return 1
    setxkbmap "$layout"
    present_terminal "printf '  %s\n' 'Keyboard layout for this session: $layout' '' \
        'To keep it after a reboot, set this in /etc/nixos/configuration.nix' \
        'and run: sudo nixos-rebuild switch' '' \
        '  services.xserver.xkb.layout = \"$layout\";'"
}

# the shells are in the system profile, not in /bin, and Kiro's alacritty.toml has no shell line to change yet
show_alacritty_shell_menu() {
    local bin=/run/current-system/sw/bin current chosen
    current=$(sed -n '/^\[terminal\.shell\]/,/^$/s/^program *= *"\(.*\)"/\1/p' "$ALACRITTY_CONF" | head -1)
    current=$(basename "${current:-$SHELL}")
    # shellcheck disable=SC2016 # _tf fills in the variable
    chosen=$(sed -n "s|^$bin/||p" /etc/shells | grep -vx sh | sort |
        rofi -dmenu -p "$(_tf 'Shell (now $current)')" -width "$MENU_WIDTH" 2>/dev/null) || return 1
    [[ -x "$bin/$chosen" && -n "$chosen" ]] || return 1
    if grep -q '^\[terminal\.shell\]' "$ALACRITTY_CONF"; then
        sed -i "/^\[terminal\.shell\]/,/^\$/s|^program *=.*|program = \"$bin/$chosen\"|" "$ALACRITTY_CONF"
    else
        printf '\n[terminal.shell]\nprogram = "%s"\n' "$bin/$chosen" >>"$ALACRITTY_CONF"
    fi
    # shellcheck disable=SC2016
    notify-send "ohmychadwm" "$(_tf 'Alacritty shell set to ${chosen}')"
}

# without PulseAudio: the sound runs on PipeWire, and starting PulseAudio next to it cuts the sound off
show_restart_hardware_menu() {
    case $(pick "$(_t "Hardware")" \
            pipewire  "$(_t "Audio (PipeWire)")" \
            wifi      "Wi-Fi" \
            bluetooth "Bluetooth") in
        pipewire)  _restart_pipewire ;;
        wifi)      present_terminal "printf 'Running: sudo systemctl restart NetworkManager\n\n'; sudo systemctl restart NetworkManager && echo Done" ;;
        bluetooth) present_terminal "printf 'Running: sudo systemctl restart bluetooth\n\n'; sudo systemctl restart bluetooth && echo Done" ;;
        *)         return 1 ;;
    esac
}

# nixpkgs dropped redshift; gammastep takes the same options
_toggle_nightlight() {
    local state_file="${HOME}/.local/state/ohmychadwm/toggles/nightlight-on"
    mkdir -p "$(dirname "$state_file")"
    pkill gammastep
    if [[ -f "$state_file" ]]; then
        rm -f "$state_file"
        gammastep -m randr -x &>/dev/null
        notify-send "$(_t "Night light")" "$(_t "Disabled")"
    else
        touch "$state_file"
        gammastep -m randr -P -O 4000 &>/dev/null &
        disown
        notify-send "$(_t "Night light")" "$(_t "Enabled (4000K)")"
    fi
}

# without auto-lock: it needs xautolock, which is not installed, and said "Enabled" anyway
show_toggle_menu() {
    local nightlight picom fastcompmgr
    nightlight=$(_t "Enable night light")
    picom=$(_t "Start picom")
    fastcompmgr=$(_t "Start fastcompmgr")
    [[ -f "${HOME}/.local/state/ohmychadwm/toggles/nightlight-on" ]] && nightlight=$(_t "Disable night light")
    pgrep -x picom       &>/dev/null && picom=$(_t "Stop picom")
    pgrep -x fastcompmgr &>/dev/null && fastcompmgr=$(_t "Stop fastcompmgr")

    case $(pick "$(_t "Toggle")" \
            nightlight  "$nightlight" \
            picom       "$picom" \
            fastcompmgr "$fastcompmgr") in
        nightlight)  _toggle_nightlight ;;
        picom)       _toggle_picom ;;
        fastcompmgr) _toggle_fastcompmgr ;;
        *)           return 1 ;;
    esac
}

show_learn_menu() {
    case $(pick "$(_t "Learn")" \
            keybindings "$(_t "Keybindings")" \
            ohmychadwm  "Ohmychadwm" \
            nixoswiki   "NixOS Wiki" \
            packages    "NixOS packages" \
            bash        "Bash" \
            fish        "Fish shell" \
            man         "$(_t "Man pages")") in
        keybindings) kiro-keybindings ;;
        ohmychadwm)  setsid "$BROWSER" "https://github.com/erikdubois/ohmychadwm" >/dev/null 2>&1 & disown ;;
        nixoswiki)   setsid "$BROWSER" "https://wiki.nixos.org" >/dev/null 2>&1 & disown ;;
        packages)    setsid "$BROWSER" "https://search.nixos.org/packages" >/dev/null 2>&1 & disown ;;
        bash)        setsid "$BROWSER" "https://devhints.io/bash" >/dev/null 2>&1 & disown ;;
        fish)        setsid "$BROWSER" "https://fishshell.com/" >/dev/null 2>&1 & disown ;;
        # NixOS builds the man page index with the system
        man)         present_terminal "man -k . | fzf --preview 'man {1}' | awk '{print \$1}' | xargs -r man" ;;
        *)           return 1 ;;
    esac
}

show_setup_menu() {
    while true; do
        case $(pick "$(_t "Setup")" \
                keybindings "$(_t "Keybinding set")" \
                keyboard    "$(_t "Keyboard")" \
                windows     "$(_t "Windows")" \
                display     "$(_t "Display")" \
                network     "$(_t "Network")" \
                defaults    "$(_t "Defaults")" \
                timezone    "$(_t "Timezone")" \
                timesync    "$(_t "Time sync")" \
                config      "$(_t "Config")" \
                reset       "$(_t "Hard reset")") in
            keybindings) show_keyboard_layout_menu || continue; return 0 ;;
            keyboard)    show_keyboard_menu        || continue; return 0 ;;
            windows)     show_windows_behaviour_menu || continue; return 0 ;;
            display)     show_display_menu  || continue; return 0 ;;
            network)     show_lanwifi_menu  || continue; return 0 ;;
            defaults)    show_defaults_menu || continue; return 0 ;;
            timezone)    present_terminal "zone=\$(timedatectl list-timezones | fzf --prompt='Timezone > ') && printf '  %s\n' 'Set this in /etc/nixos/configuration.nix and run: sudo nixos-rebuild switch' '' \"  time.timeZone = \\\"\$zone\\\";\""; return 0 ;;
            # time sync is on by default (systemd-timesyncd)
            timesync)    present_terminal "timedatectl status"; return 0 ;;
            config)      show_config_menu   || continue; return 0 ;;
            reset)       present_terminal "bash ${OHMYCHADWM_CONFIG}/scripts/backup-originals.sh --restore"; return 0 ;;
            *)           return 1 ;;
        esac
    done
}

show_main_menu() {
    while true; do
        case $(pick "ohmychadwm" \
                apps       "$(_t "Apps")" \
                appearance "$(_t "Appearance")" \
                learn      "$(_t "Learn")" \
                trigger    "$(_t "Trigger")" \
                setup      "$(_t "Setup")" \
                update     "$(_t "Update")" \
                info       "$(_t "Info")" \
                system     "$(_t "System")") in
            apps)       rofi -no-config -no-lazy-grab -show drun -modi drun -theme ~/.config/ohmychadwm/rofi/launcher2.rasi; break ;;
            appearance) show_appearance_menu || continue; break ;;
            learn)      show_learn_menu      || continue; break ;;
            trigger)    show_trigger_menu    || continue; break ;;
            setup)      show_setup_menu      || continue; break ;;
            update)     show_update_menu     || continue; break ;;
            info)       show_info_menu       || continue; break ;;
            system)     show_system_menu     || continue; break ;;
            *)          break ;;
        esac
    done
}
