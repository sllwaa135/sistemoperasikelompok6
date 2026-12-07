#!/usr/bin/env bash
set -euo pipefail

echo "[INFO] Menyiapkan dedicated system user dan direktori aplikasi..."

getent group webapp >/dev/null || sudo groupadd -r webapp

if ! id -u webapp >/dev/null 2>&1; then
    sudo useradd -r -g webapp -s /sbin/nologin -d /var/www/webapp -m -c "Web Application Daemon" webapp
    echo "[SUCCESS] User webapp berhasil dibuat."
else
    echo "[INFO] User webapp sudah tersedia."
fi

sudo mkdir -p /var/www/webapp
sudo mkdir -p /var/log/webapp
sudo chown -R webapp:webapp /var/www/webapp /var/log/webapp
sudo chmod 0750 /var/www/webapp /var/log/webapp
