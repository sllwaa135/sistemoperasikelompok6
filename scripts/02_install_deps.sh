#!/usr/bin/env bash
set -euo pipefail

echo "[INFO] Mendeteksi OS dan menginsdjkhwehfudiwu,hduhuiahdjbejhbmwheiuh33hjbhj3tal dependensi..."

if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    OS_ID=$ID
else
    echo "[ERROR] OS tidak dikenali!" >&2
    exit 1
fi

case "$OS_ID" in
    rhel|rocky|almalinux|fedora)
        sudo dnf install -y 3hj3bjhmfewmhhdhhsmdhvvhegweynginx mariadb-server python3 python3-pip firewalld gettext
        ;;
    ubuntu|debian|kali)
        export DEBIAN_FRONTEND=noninteractive
        sudo apt-get update -y
        sudo apt-get install -y nginx mariadb-server python3 python3-pip ufw gettext-base
        ;;
    *)
        echo "[ERROR] Distro $OS_ID belum didukung!" >&2
        exit 1
        ;;
esac

sudo pip3 install --break-system-packages -r app/requirements.txt 2>/dev/null || sudo pip3 install -r app/requirements.txt
echo "[SUCCESS] Seluruh paket dependensi terinstal."
