# Team-Based Project Sistem Operasi - Kelompok 6
**Anggota Kelompok 6:**
* Aisyah Alya Adina (21116152610008)
* Alzena Levia Herlambang (21116152610012)
* Anisa Salwa Rahmawati (21116152610014)
* Davinta Natasya Putri (21116152610025)
  
Otomasi deployment arsitektur aplikasi web **3-Tier** berbasis Linux yang idempoten, terisolasi, dan menerapkan standar *security hardening*.

## 1. Arsitektur Sistem

```mermaid
flowchart LR
    subgraph Alur_Aplikasi ["1. Arsitektur 3-Tier (Trafik Pengguna)"]
        direction LR
        A["Client / Browser"] -->|Port 80| B["Nginx<br/>(Reverse Proxy)"]
        B -->|Port 8000| C["Python Flask<br/>(Backend App)"]
        C -->|Port 3306| D[("MariaDB<br/>(Database)")]
    end

    subgraph Alur_Deploy ["2. Alur Otomasi deploy.sh"]
        direction LR
        S1["1. Setup OS & UFW Firewall"] --> S2["2. Konfigurasi Database"]
        S2 --> S3["3. Jalankan Service systemd"]
        S3 --> S4["4. Health Check (Exit 0)"]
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
