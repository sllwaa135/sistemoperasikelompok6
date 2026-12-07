jbkewjbfjbdsjdjkggkavdyurfkcfbjbdjbebfuhsbhgrhbbsabdbdbvye

shgd djhbdhbbesvdbrktrnvtiwjehfyrygegbx he  mznbd  cjbd kjbd  s kjbcjbdjkdbdbsbbsnc  b hbdjsishebbe hbb ckjbgeg #!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

error_handler() {
    echo "[CRITICAL ERROR] Perintah '$2' gagal di baris $1!" >&2
    exit 1
}
trap 'error_handler $LINENO "$BASH_COMMAND"' ERR
trap 'echo "[INFO] Skrip dibatalkan oleh pengguna."; exit 130' INT TERMhbdbd
svgdfnsyyrkbdvhkw wubbmxn dufnzbbfnkwgf jcbcb  skjsewdtfilznnchbx  vkfigftzdatadbcbcd nkehudggwbwytisnjjdbbvbsbd  dhbb
xvuijrgwiueergureyerbbbaynsgifnrgfrgwjrhgjfhbd
bduffkketwknbfkhsuydnrkfb

if [ ! -f .env ]; then
    cp env.example .env
    chmod 0600 .env
fi

set -a
source .env
set +a

echo "=== MEMULAI DEPLOYMENT MULTI-TIER KELOMPOK 6 ==="
bash scripts/01_setup_users.sh
bash scripts/02_install_deps.sh
bash scripts/03_configure_sec.sh
bash scripts/04_setup_service.sh
bash tests/health_check.sh
echo "=== DEPLOYMENT SELESAI 100% ==="
