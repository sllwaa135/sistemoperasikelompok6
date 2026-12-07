# Team-Based Project Sistem Operasi - Kelompok 6
**Anggota Kelompok 6:**
* Aisyah Alya Adina (21116152610008)
* Alzena Levia Herlambang (21116152610012)
* Anisa Salwa Rahmawati (21116152610014)
* Davinta Natasya Putri (21116152610025)
  
Otomasi deployment arsitektur aplikasi web **3-Tier** berbasis Linux yang idempoten, terisolasi, dan menerapkan standar *security hardening*.

## 1. Arsitektur Sistem

**1. Alur Trafik Aplikasi (Arsitektur 3-Tier):**
```mermaid
flowchart TD
    A(["🌐 Client / Browser"]) -->|HTTP Port 80| B["🛡️ Nginx (Reverse Proxy)"]
    B -->|Proxy Pass 127.0.0.1:8000| C["⚙️ Python Flask (Backend App)"]
    C -->|Loopback 127.0.0.1:3306| D[("🗄️ MariaDB (Database)")]

    style A fill:#1e293b,stroke:#38bdf8,stroke-width:2px,color:#fff
    style B fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#fff
    style C fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff
    style D fill:#581c87,stroke:#c084fc,stroke-width:2px,color:#fff
```

**2. Alur Otomasi Deployment (`deploy.sh`):**
```mermaid
flowchart TD
    S1(["1. Setup OS & UFW Firewall"]) --> S2["2. Konfigurasi Database MariaDB"]
    S2 --> S3["3. Jalankan Service systemd (user webapp)"]
    S3 --> S4(["✅ 4. Verifikasi Health Check (Exit 0)"])

    style S1 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S2 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S3 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S4 fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff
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
