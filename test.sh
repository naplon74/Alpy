#!/usr/bin/env bash
# Alpy installer for Devuan (Openbox desktop)
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/configs"
BACKUP_ROOT=""
CHOICE=""

log()  { printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ OK ]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[ERR ]\033[0m %s\n' "$*" >&2; exit 1; }

detect_os() {
    [[ -r /etc/os-release ]] || die "Cannot read /etc/os-release."
    # shellcheck disable=SC1091
    . /etc/os-release
    [[ "${ID:-}" == "devuan" ]] || {
        printf '[ERR ] Alpy currently targets Devuan only (detected: %s).\n' "${ID:-unknown}" >&2
        exit 1
    }
    ok "Devuan detected (${VERSION_CODENAME:-${VERSION_ID:-unknown}})."
}

check_context() {
    [[ $EUID -ne 0 ]] || die "Run as your normal desktop user, not root. The script uses sudo only for APT."
    [[ -d "$CONFIG_DIR/openbox" && -f "$CONFIG_DIR/openbox/rc.xml" ]] || die "Could not locate configs/ beside install.sh."
    command -v sudo >/dev/null || die "sudo is required. Install it and grant your account permission first."
    sudo -v || die "sudo authentication failed."
    command -v apt-get >/dev/null || die "apt-get not found."
}

show_menu() {
    cat <<'MENU'
---------------- Alpy installer ----------------
1) Base desktop (Xorg, LightDM, Openbox, launcher, bar,
   terminal, file manager, compositor, audio and hotkeys)
2) Recommended (base + desktop utilities)
3) Everything (recommended + optional applications)

Choose 1, 2 or 3:
MENU
}

choose_tier() {
    while :; do
        read -r -p "Selection [1-3]: " CHOICE
        case "$CHOICE" in 1|2|3) return ;; *) warn "Please enter 1, 2 or 3." ;; esac
    done
}

install_packages() {
    local -a base recommended extras selected
    base=(
        xorg xinit lightdm lightdm-gtk-greeter elogind
        openbox rofi polybar nitrogen thunar picom kitty mousepad nano
        obconf lxappearance feh pulseaudio pulseaudio-utils pavucontrol
        htop scrot xautomation x11-utils x11-xserver-utils xdg-utils
        dbus-x11 brightnessctl xscreensaver papirus-icon-theme fonts-dejavu
    )
    recommended=(
        firefox-esr dunst xfce4-power-manager blueman xfce4-clipman
        flameshot xfce4-screenshooter policykit-1-gnome
    )
    extras=(
        arandr gparted synaptic file-roller mpv
        volumeicon-alsa obmenu yad cava fastfetch
    )

    selected=("${base[@]}")
    if [[ "$CHOICE" -ge 2 ]]; then selected+=("${recommended[@]}"); fi
    if [[ "$CHOICE" -ge 3 ]]; then selected+=("${extras[@]}"); fi

    log "Refreshing APT package indexes..."
    sudo apt-get update

    # Core packages are mandatory: fail early rather than leave an unusable desktop.
    local pkg
    for pkg in "${base[@]}"; do
        apt-cache show "$pkg" >/dev/null 2>&1 || die "Required package '$pkg' is unavailable in configured APT repositories."
    done

    # Optional tier packages can differ between Devuan releases/repositories.
    local -a available
    available=("${base[@]}")
    for pkg in "${selected[@]:${#base[@]}}"; do
        if apt-cache show "$pkg" >/dev/null 2>&1; then
            available+=("$pkg")
        else
            warn "Skipping unavailable package: $pkg"
        fi
    done

    if [[ "$CHOICE" -ge 2 ]]; then
        echo; echo "NetworkManager can take over interfaces currently managed by ifupdown."
        read -r -p "Install NetworkManager + its tray applet? [y/N]: " answer
        case "$answer" in
            y|Y|yes|YES)
                if apt-cache show network-manager-gnome >/dev/null 2>&1; then
                    available+=(network-manager-gnome)
                else
                    warn "network-manager-gnome is not available in these repositories."
                fi
            ;;
            *) log "Skipping NetworkManager integration; existing networking is left alone." ;;
        esac
    fi

    log "Installing ${#available[@]} packages. APT may ask which display manager to use."
    if ! sudo apt-get install -y --no-install-recommends "${available[@]}"; then
        die "APT installation failed. Review the package error above and rerun after fixing it."
    fi
    ok "Package installation completed."
}

backup_and_copy() {
    local rel src dst
    local stamp
    stamp="$(date +%Y%m%d-%H%M%S)"
    BACKUP_ROOT="${HOME}/.local/share/alpy-backups/${stamp}"
    mkdir -p "$BACKUP_ROOT"

    # Preserve user configuration before overlaying Alpy files.
    for rel in openbox rofi polybar kitty gtk-2.0 gtk-3.0 gtk-4.0 fastfetch cava; do
        src="${CONFIG_DIR}/${rel}"
        [[ -e "$src" ]] || continue
        dst="${HOME}/.config/${rel}"
        if [[ -e "$dst" ]]; then
            mkdir -p "${BACKUP_ROOT}/.config"
            cp -a "$dst" "${BACKUP_ROOT}/.config/"
            log "Backed up ~/.config/${rel}"
        fi
        mkdir -p "$dst"
        cp -a "$src/." "$dst/"
    done

    # Polybar is user-scoped; never write into /etc/polybar or require root for configs.
    mkdir -p "${HOME}/.local/bin" "${HOME}/Pictures/screenshots"
    if [[ -e "${HOME}/.local/bin/alpy-battery" ]]; then
        mkdir -p "${BACKUP_ROOT}/.local/bin"
        cp -a "${HOME}/.local/bin/alpy-battery" "${BACKUP_ROOT}/.local/bin/"
    fi
    if [[ -f "${SCRIPT_DIR}/scripts/alpy-battery.sh" ]]; then
        install -m 0755 "${SCRIPT_DIR}/scripts/alpy-battery.sh" "${HOME}/.local/bin/alpy-battery"
    fi
    chmod +x "${HOME}/.config/openbox/autostart" 2>/dev/null || true
    ok "Alpy configuration installed into ~/.config."
    if [[ -d "$BACKUP_ROOT/.config" ]]; then
        log "Previous config backup: ${BACKUP_ROOT}/.config"
    fi
}

finish_message() {
    cat <<EOF

Alpy files and selected packages are installed.

Next:
  • Log out and choose the "Openbox" session in LightDM (if available).
  • If you already use another display manager, keep it; no display-manager
    switch was forced.
  • If NetworkManager is not your current network service, do not enable it
    blindly. The applet only works when NetworkManager is running.
  • Review the Openbox hotkeys in ~/.config/openbox/rc.xml.

Backup: ${BACKUP_ROOT}
EOF
}

main() {
    printf 'Alpy Openbox installer by naplon74\n\n'
    detect_os
    check_context
    show_menu
    choose_tier
    install_packages
    backup_and_copy
    finish_message
}
main "$@"
