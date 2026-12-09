detect_os() {
    OS_ID=$(grep '^ID=' /etc/os-release | cut -d= -f2 | tr -d '"')

    case "$OS_ID" in
        devuan)
            echo "[OK] Devuan detected. Proceeding."
            ;;
        debian)
            echo "[WARNING] Debian detected."
            echo "Alpy for Debian has not been released yet."
            exit 1
            ;;
        *)
            echo "[ERROR] Unsupported distribution: $OS_ID"
            echo "Alpy currently supports Devuan only."
            exit 1
            ;;
    esac
}

menu() {
    echo "--------- Alpy installer "---------""
    echo "[1] - Base packages"
    echo "      - openbox (Window manager)"
    echo "      - rofi (Application launcher)"
    echo "      - polybar (Status panel)"
    echo "      - nitrogen (Wallpaper manager)"
    echo "      - thunar (File manager)"
    echo "      - picom (Compositor)"
    echo
    echo "[2] - Recommended packages"
    echo "      - lightdm (Display manager)"
    echo "      - lightdm-gtk-greeter (Login screen)"
    echo "      - kitty (Terminal emulator)"
    echo "      - lxappearance (GTK theme manager)"
    echo "      - obconf (Openbox configurator)"
    echo "      - dunst (Notification daemon)"
    echo "      - xfce4-power-manager (Power management)"
    echo "      - network-manager-gnome (Network tray applet)"
    echo "      - pavucontrol (Audio mixer)"
    echo "      - blueman (Bluetooth manager)"
    echo "      - xfce4-clipman (Clipboard manager)"
    echo "      - flameshot (Screenshot tool)"
    echo
    echo "[3] - Everything"
    echo "      - feh (Image viewer)"
    echo "      - arandr (Display configuration)"
    echo "      - gparted (Partition manager)"
    echo "      - synaptic (Graphical package manager)"
    echo "      - file-roller (Archive manager)"
    echo "      - mpv (Media player)"
    echo "      - xfce4-notifyd (Notification daemon)"
    echo "      - volumeicon-alsa (Volume tray icon)"
    echo "      - obmenu (Openbox menu editor)"
    echo "      - yad (Dialog utility)"
    echo
    echo "Choose what to install : "
}


echo "[INFO] Alpy open box installer by naplon74"
echo

detect_os

if ! command -v curl >/dev/null 2>&1; then
    echo "[ERROR] curl is not installed."
    echo "Please install curl before running Alpy."
    exit 1
fi

echo "[OK] curl is installed."

menu
read choice

if [ "$choice" -eq 1 ]; then
  echo "1"
elif [ "$choice" -eq 2 ]; then
  echo "2"
elif [ "$choice" -eq 3 ]; then
  echo "3"
else
  echo "Invalid option."
  sleep 2
  clear  
  menu
  read choice
fi

