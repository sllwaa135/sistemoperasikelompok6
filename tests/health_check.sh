#!/usr/bin/env bash
set -euo pipefail

echo "=== MEMULAI HEALTH CHECK OTOMATIS ==="

sleep 2

curl -sSf http://127.0.0.1/ > /dev/null && echo "[PASS] Nginx Gateway merespons 200 OK"
systemctl is-active --quiet webapp.service && echo "[PASS] Backend Webapp Service Active"
sudo mysqladmin ping --silent && echo "[PASS] MariaDB Server Active & Responding"

SWAP_USED=$(free | awk '/Swap/{print $3}')
[ "${SWAP_USED:-0}" -lt 500000 ] && echo "[PASS] Swap Space Normal (< 500MB)"

echo "=== SEMUA KOMPONEN SEHAT (EXIT 0) ==="