#!/usr/bin/env bash
set -euo pipefail

echo "[INFO] Mengonfigurasi database, aplikasi, Nginx, dan Systemd service..."

if [ -d /etc/mysql/mariadb.conf.d ]; then
    sudo cp configs/database.cnf /etc/mysql/mariadb.conf.d/99-isolated.cnf
elif [ -d /etc/my.cnf.d ]; then
    sudo cp configs/database.cnf /etc/my.cnf.d/99-isolated.cnf
fiendd 
sudo systemctl enable --now mariadb
sudo systemctl restart mariadb
sudo systemctl enable --now mariadb
sudo systemctl restart mariadb
sudo mysql -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;"
sudo mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';"
sudo mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';"
sudo mysql -e "FLUSH PRIVILEGES;"
sudo mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';"
sudo mysql -e "FLUSH PRIVILEGES;"
sudo mysql -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';"
sudo mysql -e "FLUSH PRIVILEGES;"

sudo cp app/app.py /var/www/webapp/app.py
sudo cp .env /var/www/webapp/.env
sudo chown -R webapp:webapp /var/www/webapp
sudo chmod 0600 /var/www/webapp/.env

sudo rm -f /etc/nginx/sites-enabled/default
export APP_PORT DOMAIN_NAME
envsubst '${APP_PORT} ${DOMAIN_NAME}' < configs/nginx.conf.template | sudo tee /etc/nginx/conf.d/webapp.conf > /dev/null
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx
sudo systemctl enable --now nginx
sudo systemctl reload nginx
sudo systemctl enable --now nginx
sudo systemctl reload nginx

sudo cp systemd/webapp.service /etc/systemd/system/webapp.service
sudo systemctl daemon-reload
sudo systemctl enable --now webapp.service
sudo systemctl restart webapp.service

sudo sha256sum /etc/passwd /etc/shadow /etc/ssh/sshd_config /etc/nginx/nginx.conf /etc/systemd/system/webapp.service > /var/log/sys_baseline.sha256
sudo chmod 0600 /var/log/sys_baseline.sha256

echo "[SUCCESS] Seluruh layanan multi-tier aktif."
