# 🚀 Team-Based Project Sistem Operasi — Kelompok 6

Implementasi otomatisasi infrastruktur *web server* berbasis arsitektur **3-Tier** (**Nginx → Python Backend sebagai systemd service → MariaDB**) pada sistem operasi **Kali Linux (Debian-based)**. Seluruh proses *provisioning*, konfigurasi keamanan (*security hardening*), dan pengujian otomatis dirangkum dalam satu skrip orkestrator utama (`./deploy.sh`) yang bersifat *zero-touch* dan **idempoten** (aman dijalankan berulang kali tanpa menimbulkan error maupun perubahan status akhir).

---

## 👥 Pembagian Peran & Anggota Kelompok 6

| No | Nama Lengkap | NIM | Akun GitHub | Peran & Tanggung Jawab |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **Anisa Salwa Rahmawati** | `21116152610014` | [@sllwaa135](https://github.com/sllwaa135) | **Integrator & Master Installer** (`deploy.sh`, manajemen branch `main`, integrasi & uji idempotensi) |
| 2 | **Davinta Natasya** | `21116152610025` | [@davintanatasya](https://github.com/davintanatasya) | **Provisioning & Dependencies** (`scripts/`, `env.example`, `configs/`) |
| 3 | **Leviia Zena** | `21116152610012` | [@leviiazena20-A](https://github.com/leviiazena20-A) | **Systemd & Nginx Gateway** (`systemd/`, `configs/`, `app/`, `scripts/`) |
| 4 | **Aisyah Alya Adina** | `21116152610008` | [@aisyahalyaadina-code](https://github.com/aisyahalyaadina-code) | **Security, Docs & QA Git** (`scripts/`, `tests/`, `README.md`, `.gitignore`) |

---

## 1. Architecture Components

Sistem memisahkan lapisan jaringan publik, pemrosesan aplikasi, dan penyimpanan data ke dalam tiga komponen utama yang terisolasi pada **Kali Linux**:

| Tier | Komponen | Alamat & Port | Peran & Isolasi Keamanan |
| :--- | :--- | :--- | :--- |
| **Tier 1 (Presentation)** | **Nginx** (`Reverse Proxy`) | `0.0.0.0:80` (Publik) | Satu-satunya pintu masuk trafik HTTP eksternal; meneruskan *request* ke backend sambil menyuntikkan header klien (`X-Real-IP`, `X-Forwarded-For`). |
| **Tier 2 (Application)** | **Python Backend Service** (`systemd`) | `127.0.0.1:8000` (Loopback) | Berjalan di latar belakang menggunakan akun sistem non-root (`webapp`) dengan pembatasan hak akses (*systemd sandboxing*) dan pemulihan otomatis (`Restart=always`). |
| **Tier 3 (Data)** | **MariaDB Server** | `127.0.0.1:3306` (Loopback) | Menyimpan data aplikasi secara lokal; diikat eksklusif pada `127.0.0.1` dan diblokir dari akses luar oleh firewall **UFW**. |

---

## 2. Request Flow

```mermaid in lovehjhvhjghvnhgv
flowchart TD
    C(["🌐 Client / Browser"]) -->|1. HTTP Request Port 80| N["🛡️ Tier 1: Nginx Reverse Proxy"]
    N -->|2. Proxy Pass 127.0.0.1:8000| A["⚙️ Tier 2: Python Backend Service (User: webapp)"]
    A -->|3. Local Query 127.0.0.1:3306eekehkhek| D[("🗄️ Tier 3: MariaDB (Loopback Only)")]
    D -->|4. Data Response| A
    A -->|5. JSON / HTTP Response| N
    N -->|6. Final HTTP Response| C

    style C fill:#1e293b,stroke:#38bdf8,stroke-width:2px,color:#fff
    style N fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#fff
    style A fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff
    style D fill:#581c87,stroke:#c084fc,stroke-width:2px,color:#fff
```

---

## 3. Repository Structure

```text
sistemoperasikelompok6/
├── app/                # Kode sumber aplikasi web backend Python
├── configs/            # Konfigurasi Nginx Reverse Proxy & pengerasan MariaDB
├── scripts/            # Skrip Bash modular (user, paket APT, UFW, layanan)
├── systemd/            # Definisi unit systemd service dengan kernel sandboxing
├── tests/              # Skrip smoke test otomatis (health_check.sh)
├── deploy.sh           # Skrip orkestrator deployment utama (zero-touch & idempoten)
├── env.example         # Template variabel lingkungan (tanpa kredensial asli)
├── .gitignore          # Pengecualian file sensitif (.env) dan log deployment
└── README.md           # Dokumentasi lengkap proyek Kelompok 6
```

---

## 4. Deployment Execution Order

Saat `./deploy.sh` dijalankan, seluruh tahapan dieksekusi secara berurutan dari persiapan environment hingga verifikasi akhir:

```mermaid
flowchart TD
    S0(["1. Preflight Checks & Load .env"]) --> S1["2. Setup User Non-Root (webapp) & Direktori"]
    S1 --> S2["3. Instalasi Paket APT & Konfigurasi MariaDB"]
    S2 --> S3["4. Konfigurasi Firewall UFW (Port 22 & 80)"]
    S3 --> S4["5. Deploy App, Render Nginx & Aktivasi Systemd"]
    S4 --> S5(["✅ 6. Eksekusi Smoke Test (tests/health_check.sh → Exit 0)"])

    style S0 fill:#1e293b,stroke:#94a3b8,stroke-width:2px,color:#fff
    style S1 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S2 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S3 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S4 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S5 fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff
```

---

## 5. Required Dependencies

* **Sistem Operasi:** Kali Linux (berbasis Debian) dengan manajer paket `apt`.
* **Hak Akses:** Pengguna `root` atau akun dengan `sudo`.
* **Paket Sistem (diinstal otomatis oleh skrip):**
  * `nginx` — Web server dan *reverse proxy*.
  * `mariadb-server` — Sistem manajemen basis data relasional.
  * `python3` — Runtime untuk layanan aplikasi backend.
  * `gettext-base` — Menyediakan utilitas `envsubst` untuk merender konfigurasi Nginx.
  * `ufw` — *Uncomplicated Firewall* untuk pembatasan port jaringan.
  * `curl` — Pengujian respons endpoint HTTP saat *health check*.

---

## 6. Installation and Quick Start

1. **Clone repositori dan masuk ke direktori proyek:**
   ```bash
   git clone [https://github.com/sllwaa135/sistemoperasikelompok6.git](https://github.com/sllwaa135/sistemoperasikelompok6.git)
   cd sistemoperasikelompok6
   ```

2. **Salin template konfigurasi `.env` dan sesuaikan isinya (jangan di-commit ke Git):**
   ```bash
   cp env.example .env
   nano .env
   ```

3. **Jalankan skrip orkestrator deployment utama:**
   ```bash
   chmod +x deploy.sh
   sudo ./deploy.sh
   ```

4. **Jalankan verifikasi kesehatan sistem secara mandiri:**
   ```bash
   bash tests/health_check.sh
   ```

---

## 7. Configuration

Seluruh parameter dinamis dibaca dari file `.env` (dengan template `env.example`) sehingga tidak ada kredensial yang ditulis langsung di dalam kode (*zero hardcoded credentials*):

| Variabel | Contoh Nilai | Status | Keterangan |
| :--- | :--- | :--- | :--- |
| `DB_NAME` | `webapp_db` | **Wajib** | Nama database MariaDB yang diinisialisasi secara otomatis. |
| `DB_USER` | `webapp_user` | **Wajib** | Nama akun database khusus dengan akses terbatas pada `localhost`. |
| `DB_PASS` | *(rahasia)* | **Wajib** | Kata sandi database; disimpan aman di luar repositori dengan izin akses terbatas. |
| `APP_PORT` | `8000` | Opsional | Port internal layanan backend Python pada antarmuka `127.0.0.1` (default: `8000`). |
| `DOMAIN_NAME` | `_` | Opsional | Direktif `server_name` pada virtual host Nginx (default: `_`). |

---

## 8. Technical Design Decisions

* **Strict Mode & Error Trapping (`set -Eeuo pipefail`):** Menggunakan `-E` (*errtrace*) agar handler kesalahan (`trap ... ERR`) tetap menangkap nomor baris dan perintah yang gagal meskipun terjadi di dalam fungsi modular, serta menangani interupsi `Ctrl+C` (`INT`/`TERM`) dengan kode keluar standar `130`.
* **Idempotensi Berbasis Pengecekan State:** Skrip memeriksa keberadaan user/grup (`getent`/`id`), membuat direktori beserta izin kepemilikannya secara atomik (`install -d`), dan membandingkan file konfigurasi (`cmp -s`) sebelum me-*reload* layanan sehingga eksekusi `./deploy.sh` dua kali berturut-turut menghasilkan status yang identik tanpa error.
* **Isolasi Jaringan & Hardening Loopback:** Port `3306` (MariaDB) dan `8000` (Python backend) dikunci hanya pada `127.0.0.1`, sementara firewall **UFW** dikonfigurasi dengan aturan *default deny incoming* dan hanya membuka akses `22/tcp` (SSH) serta `80/tcp` (HTTP).
* **Systemd Sandboxing & Self-Healing:** Unit service dijalankan sebagai user non-root `webapp` (`/sbin/nologin`) dengan direktif keamanan kernel (`ProtectSystem=strict`, `ProtectHome=true`, `PrivateTmp=true`, `NoNewPrivileges=true`) serta pemulihan proses otomatis (`Restart=always`) apabila proses backend terhenti secara tiba-tiba.
* **Substitusi Variabel Terbatas (`envsubst`):** Menggunakan daftar variabel eksplisit (`envsubst '${APP_PORT} ${DOMAIN_NAME}'`) agar variabel internal Nginx seperti `$host`, `$remote_addr`, dan `$proxy_add_x_forwarded_for` tetap utuh saat file konfigurasi dirender.

---

## 🧪 Bukti Pengujian & Troubleshooting (Kali Linux)

* **Uji Idempotensi (`./deploy.sh` 2x Run):** Kedua eksekusi berjalan tanpa *prompt* interaktif dan selesai dengan status **`Exit 0`**.
* **Audit Layanan & Keamanan:**
  * Seluruh layanan (`nginx`, `mariadb`, dan backend service) berstatus `active (running)`.
  * Port `3306` (MariaDB) dan `8000` (Python) hanya mendengarkan koneksi lokal (`127.0.0.1`).
  * Pengujian *self-healing* (`kill -9` pada PID layanan backend) berhasil membangkitkan proses baru secara otomatis dalam beberapa detik.
* **Troubleshooting Umum:**
  * **Konflik Default Site Nginx:** Menghapus `/etc/nginx/sites-enabled/default` agar konfigurasi *reverse proxy* aplikasi menjadi penerima utama trafik `Port 80`.
  * **Aturan Firewall UFW:** Port `22/tcp` (SSH) dan `80/tcp` (HTTP) diizinkan terlebih dahulu sebelum menjalankan `ufw --force enable`.
