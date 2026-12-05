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


echo "[INFO] Alpy open box installer by naplon74"
echo

detect_os

if ! command -v curl >/dev/null 2>&1; then
    echo "[ERROR] curl is not installed."
    echo "Please install curl before running Alpy."
    exit 1
fi

echo "[OK] curl is installed."