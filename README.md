# Team-Based Project Sistem Operasi - Kelompok 6
**Anggota Kelompok 6:**
* Aisyah Alya Adina (21116152610008)
* Alzena Levia Herlambang (21116152610012)
* Anisa Salwa Rahmawati (21116152610014)
* Davinta Natasya Putri (21116152610025)
  
Otomasi deployment arsitektur aplikasi web **3-Tier** berbasis Linux yang idempoten, terisolasi, dan menerapkan standar *security hardening*.

## 1. Arsitektur Sistem

```mermaid
flowchart TD
    User([Client / Browser]) -->|HTTP Port 80| Nginx[Presentation Tier: Nginx Reverse Proxy]
    Nginx -->|Proxy Pass 127.0.0.1:8000| Flask[Application Tier: Python Flask + Gunicorn]
    Flask -->|Loopback 127.0.0.1:3306| MariaDB[(Data Tier: MariaDB Database)]

    subgraph Automation & Security
        Deploy[deploy.sh Zero-Touch] --> Systemd[systemd Sandboxing: user webapp]
        Systemd --> Flask
        UFW[UFW Firewall Hardening] --> Nginx
        Health[tests/health_check.sh] -.->|Verifikasi Exit 0| Flask
    end
```
* **Presentation Tier (Reverse Proxy):** Nginx (`Port 80`) meneruskan trafik eksternal ke aplikasi backend secara lokal.
* **Application Tier (Backend Service):** Python Flask (`127.0.0.1:8000`) dikelola oleh `systemd` dengan user sistem non-root (`webapp`) dan sandboxing kernel.
* **Data Tier (Database):** MariaDB diisolasi penuh hanya pada antarmuka loopback (`127.0.0.1:3306`).

## 2. Struktur Direktori
* `deploy.sh` — Skrip orkestrasi utama (*zero-touch deployment*).
* `env.example` — Template variabel lingkungan (*environment variables*).
* `app/` — Kode sumber aplikasi Flask (`app.py`) dan dependensi Python (`requirements.txt`).
* `configs/` — Template konfigurasi Nginx dan isolasi MariaDB.
* `scripts/` — Modul instalasi terurut (`01_setup_users.sh` hingga `04_setup_service.sh`).
* `systemd/` — Unit file `webapp.service` dengan direktif keamanan kernel.
* `tests/` — Skrip verifikasi kesehatan layanan otomatis (`health_check.sh`).

## 3. Cara Deployment (Fresh VM < 5 Menit)
Jalankan perintah berikut pada VM Linux (Ubuntu/Debian/Kali/RHEL/Rocky):

```bash
git clone https://github.com/sllwaa135/sistemoperasikelompok6.git /tmp/tbp-deploy
cd /tmp/tbp-deploy
sudo bash deploy.sh
