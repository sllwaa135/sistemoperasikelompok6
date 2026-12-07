# 🚀 Milestone 2 (UK5): Automated 3-Tier Web Stack Deployment

Implementasi otomatisasi infrastruktur *web server* berbasis arsitektur **3-Tier** (**Nginx → Python Backend sebagai systemd service → MariaDB**) pada sistem operasi Linux (Kali Linux). Seluruh proses provisioning, pengerasan keamanan (*security hardening*), dan pengujian dibangun dalam satu orkestrator utama (`./deploy.sh`) yang bersifat *zero-touch* dan **idempoten** (aman dijalankan berulang kali tanpa menimbulkan error maupun perubahan status akhir).

---

## 👥 Pembagian Peran & Kontribusi Tim (Kelompok 6)

| No | Anggota / Akun GitHub | Peran Utama | File & Komponen Tanggung Jawab |
| :--- | :--- | :--- | :--- |
| 1 | **Anisa Salwa Rahmawati**<br>([@sllwaa135](https://github.com/sllwaa135)) | **Integrator & Master Installer** | `deploy.sh`, manajemen branch `main`, integrasi & merge PR, uji idempotensi |
| 2 | **Davinta Natasya**<br>([@davintanatasya](https://github.com/davintanatasya)) | **Provisioning & Dependencies** | `scripts/01_setup_users.sh`, `scripts/02_install_deps.sh`, `env.example`, `configs/database.cnf` |
| 3 | **Leviia Zena**<br>([@leviiazena20-A](https://github.com/leviiazena20-A)) | **Systemd & Nginx Gateway** | `systemd/webapp.service`, `configs/nginx.conf.template`, `app/app.py`, `scripts/04_deploy_services.sh` |
| 4 | **Aisyah Alya Adina**<br>([@aisyahalyaadina-code](https://github.com/aisyahalyaadina-code)) | **Security, Docs & QA Git** | `scripts/03_configure_sec.sh`, `tests/health_check.sh`, `README.md`, `.gitignore`, Linting (`shellcheck`) |

---

## 🏗️ Arsitektur Sistem (3-Tier)

```mermaid
flowchart TD
    C(["🌐 Internet Client / Browser"]) -->|HTTP Port 80/443| N["🛡️ Tier 1: Nginx Reverse Proxy"]
    N -->|Proxy Pass 127.0.0.1:8000| A["⚙️ Tier 2: webapp.service (User: webapp)"]
    A -->|Loopback 127.0.0.1:3306| D[("🗄️ Tier 3: MariaDB (Loopback Only)")]

    style C fill:#1e293b,stroke:#38bdf8,stroke-width:2px,color:#fff
    style N fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#fff
    style A fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff
    style D fill:#581c87,stroke:#c084fc,stroke-width:2px,color:#fff
```

### Alur Eksekusi `deploy.sh`

```mermaid
flowchart TD
    S0(["Preflight Checks & Load .env"]) --> S1["01_setup_users.sh (User webapp & Direktori)"]
    S1 --> S2["02_install_deps.sh (Paket OS & MariaDB Hardening)"]
    S2 --> S3["03_configure_sec.sh (Firewall UFW / firewalld & SELinux)"]
    S3 --> S4["04_deploy_services.sh (App, Nginx Template & Systemd Sandboxing)"]
    S4 --> S5(["✅ tests/health_check.sh (Smoke Test & Exit 0)"])

    style S0 fill:#1e293b,stroke:#94a3b8,stroke-width:2px,color:#fff
    style S1 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S2 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S3 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S4 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S5 fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff
```

---

## 📋 Prasyarat (Prerequisites)

* Virtual Machine / Server Linux bersih berbasis **Ubuntu / Debian** (termasuk Kali Linux) atau **RHEL / Rocky / AlmaLinux**.
* Akses pengguna **`root`** atau user dengan **`passwordless sudo`**.
* Koneksi internet aktif untuk mengunduh paket sistem (`nginx`, `mariadb-server`, `python3`, `gettext-base`, `curl`, `ufw`).

---

## ⚡ Quick Start (Instalasi & Pengujian)

1. **Clone repositori dan masuk ke direktori proyek:**
   ```bash
   git clone [https://github.com/sllwaa135/sistemoperasikelompok6.git](https://github.com/sllwaa135/sistemoperasikelompok6.git)
   cd sistemoperasikelompok6
   ```

2. **Siapkan file konfigurasi `.env` (jangan pernah di-commit ke Git):**
   ```bash
   cp env.example .env
   nano .env   # Ubah DB_PASS dengan password yang kuat (hindari karakter petik tunggal ')
   ```

3. **Jalankan orkestrator deployment utama:**
   ```bash
   chmod +x deploy.sh
   sudo ./deploy.sh
   ```

4. **Jalankan pengujian kesehatan sistem secara mandiri:**
   ```bash
   bash tests/health_check.sh
   ```

---

## ⚙️ Konfigurasi Variabel & Keputusan Desain

### Tabel Variabel Lingkungan (`.env`)

| Variabel | Contoh Nilai | Keterangan |
| :--- | :--- | :--- |
| `DB_NAME` | `webapp_db` | **Wajib.** Nama database MariaDB yang dibuat secara otomatis. |
| `DB_USER` | `webapp_user` | **Wajib.** Akun pengguna khusus database dengan hak akses terbatas pada `localhost`. |
| `DB_PASS` | *(rahasia)* | **Wajib.** Kredensial database; disalin ke `/etc/webapp/webapp.env` dengan izin `0640` milik `root:webapp`. |
| `APP_PORT` | `8000` | Opsional (default: `8000`). Port internal backend Python pada alamat loopback `127.0.0.1`. |
| `DOMAIN_NAME` | `_` | Opsional (default: `_`). Nama domain pada blok `server_name` Nginx. |

### Keputusan Desain Teknis (Design Decisions)

* **`Wants=mariadb.service` vs `Requires=mariadb.service`:** Menggunakan `Wants=` (*soft dependency*) pada `webapp.service` agar layanan backend tetap dapat menyala dan melayani *endpoint* `/health` (melaporkan status `"db": "down"`) meskipun database sedang mengalami *restart* sementara, sehingga tidak memicu *crash-loop* sistem.
* **Strict Mode & Error Trapping (`set -Eeuo pipefail`):** Flag `-E` (*errtrace*) diaktifkan agar fungsi `trap ... ERR` tetap mewarisi konteks baris kesalahan di dalam seluruh fungsi modul yang di-*source*, sementara trap `INT TERM` menangani pembatalan `Ctrl+C` dengan kode keluar standar `130`.
* **Idempotensi dengan `install -d` dan `cmp -s`:** Menggunakan `install -d -o webapp -g webapp -m 0750` untuk membuat direktori sekaligus menetapkan kepemilikan dan izin dalam satu perintah atomik yang aman diulang. Pembaruan file konfigurasi Nginx/systemd selalu dibandingkan dulu dengan `cmp -s` agar layanan tidak di-*reload* tanpa perubahan nyata.
* **Substitusi Variabel Terbatas pada `envsubst`:** Menjalankan `envsubst '${APP_PORT} ${DOMAIN_NAME}'` dengan tanda kutip tunggal agar variabel bawaan Nginx seperti `$host`, `$remote_addr`, dan `$proxy_add_x_forwarded_for` tidak terhapus menjadi string kosong.

---

## 🧪 Bukti Pengujian (Test Evidence)

### 1. Uji Idempotensi Dua Kali Eksekusi (`./deploy.sh`)
```text
[INFO] Starting preflight checks...
[SUCCESS] User webapp created.
[INFO] Configuring MariaDB hardening and database...
[INFO] Configuring UFW firewall rules...
[INFO] Rendering Nginx configuration & installing systemd unit...
[PASS] nginx active
[PASS] mariadb active
[PASS] webapp active
[PASS] HTTP/health via nginx
[PASS] DB not publicly bound
[PASS] app runs as webapp
[PASS] webapp has no shell
[PASS] 50 requests succeed
Result: 8 passed, 0 failed
[SUCCESS] Deployment finished.
```
* **Eksekusi ke-1 & ke-2:** Keduanya selesai dengan kode keluaran **`Exit 0`** tanpa prompt interaktif, dengan hash SHA-256 identik pada `/etc/nginx/conf.d/webapp.conf`, `/etc/systemd/system/webapp.service`, `/etc/webapp/webapp.env`, dan `/var/www/webapp/app.py`, serta hanya satu entri `webapp` pada `getent passwd webapp`.

### 2. Audit Keamanan & Self-Healing (`systemd-analyze` & `kill -9`)
* **Systemd Sandboxing:** Direktif `ProtectSystem=strict`, `ProtectHome=true`, `PrivateTmp=true`, `NoNewPrivileges=true`, `PrivateDevices=true`, `ProtectKernelTunables=true`, `ProtectKernelModules=true`, `ProtectControlGroups=true`, `RestrictNamespaces=true`, `LockPersonality=true`, dan `CapabilityBoundingSet=` aktif membatasi ruang gerak proses backend.
* **Self-Healing (`Restart=always`, `RestartSec=5s`):** Saat proses utama (`MainPID`) dihentikan paksa dengan `sudo kill -9 <MainPID>`, `systemd` otomatis membangkitkan proses baru dengan **PID baru** dalam waktu ~5 detik dan status tetap `Active: active (running)`.
* **Static Analysis (`shellcheck`):** Seluruh skrip (`deploy.sh`, `scripts/*.sh`, `tests/*.sh`) telah diperiksa menggunakan `shellcheck -x` tanpa peringatan (*zero warnings*).

---

## 🛠️ Troubleshooting

* **Konflik Default Site Nginx (Ubuntu/Debian):** Skrip `04_deploy_services.sh` secara otomatis menghapus `/etc/nginx/sites-enabled/default` dan menetapkan `default_server` pada `/etc/nginx/conf.d/webapp.conf` agar permintaan HTTP Port 80 tidak tertangkap halaman bawaan Nginx.
* **SELinux Memblokir Koneksi Nginx ke Port 8000 (RHEL/Rocky/Alma):** Pada distro dengan SELinux aktif (*Enforcing*), `03_configure_sec.sh` mengaktifkan boolean `sudo setsebool -P httpd_can_network_connect 1` agar Nginx diizinkan meneruskan trafik ke `127.0.0.1:8000`.
* **Akses SSH Terkunci oleh Firewall:** Aturan `ufw allow 22/tcp` (atau `--add-service=ssh` pada `firewalld`) selalu dieksekusi **sebelum** mengaktifkan firewall (`ufw --force enable`) untuk mencegah terputusnya koneksi remote VM.
