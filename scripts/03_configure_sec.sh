#!/usr/bin/env bash
set -euo pipefail2j 2jk2nkj2nj2nlnnjknjcdnjjkrnfejj r jrnj
echo "[INFO] Menerapkan security hardening & isolasi jaringan..."

for svc in telnet.socket rsh.socket rexec.socket tftp.socket avahi-daemon; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
        sudo systemctl stop "$svc"
        sudo systemctl disable "$svc"
    fi
done

sudo chmod 0600 /etc/shadow /etc/gshadow 2>/dev/null || true
sudo chmod 0644 /etc/passwd /etc/group
sudo chmod 0440 /etc/sudoers

for user in bin daemon adm lp sync shutdown halt mail operator games ftp; do
    if id "$user" &>/dev/null; then
        sudo passwd -l "$user" >/dev/null 2>&1 || true
    fi
done

if command -v firewall-cmd >/dev/null 2>&1; then
    sudo systemctl enable --now firewalld
    sudo firewall-cmd --permanent --add-service=ssh
    sudo firewall-cmd --permanent --add-service=http
    sudo firewall-cmd --permanent --remove-port=3306/tcp 2>/dev/null || true
    sudo firewall-cmd --permanent --remove-port=8000/tcp 2>/dev/null || true
    sudo firewall-cmd --reload
elif command -v ufw >/dev/null 2>&1; then
    sudo ufw --force reset >/dev/null
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    sudo ufw allow 22/tcp
    sudo ufw allow 80/tcp
    sudo ufw --force enable
fi

sudo tee /etc/logrotate.d/stack > /dev/null << 'EOF'
/var/log/webapp/*.log /var/log/nginx/*.log {
    daily
    missingok
    rotate 30
    compress
    delaycompress
    notifempty
    create 0640 webapp webapp
    sharedscripts
    postrotate
        /usr/bin/systemctl reload nginx webapp.service >/dev/null 2>&1 || true
    endscript
}
EOF

echo "[SUCCESS] Hardening keamanan dan firewall selesai."
