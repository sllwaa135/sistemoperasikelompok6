# 🚀 Team-Based Project Sistem Operasi — Kelompok 6

Implementasi otomatisasi infrastruktur web server berbasis arsitektur **3-Tier** yang aman, terisolasi, dan *idempotent* di lingkungan Linux menggunakan **Nginx**, **Python Flask (Gunicorn)**, **MariaDB**, **systemd**, serta **UFW Firewall**.

---

## 👥 Anggota Kelompok 6

| No | Nama Lengkap | NIM | Akun GitHub |
| :--- | :--- | :--- | :--- |
| 1 | Anisa Salwa Rahmawati | 21116152610014 | [@sllwaa135](https://github.com/sllwaa135) |
| 2 | Aisyah Alya Adina | 21116152610008 | [@aisyahalyaadina-code](https://github.com/aisyahalyaadina-code) |
| 3 | Davinta Natasya Putri | 21116152610025 | [@davintanatasya](https://github.com/davintanatasya) |
| 4 | Alzena Levia Herlambang | 21116152610012 | [@leviiazena20-A](https://github.com/leviiazena20-A) |

---

## 🏗️ 1. Arsitektur Sistem (3-Tier)

Sistem memisahkan lapisan antarmuka jaringan, pemrosesan aplikasi, dan penyimpanan data untuk menjamin keamanan serta kemudahan pemeliharaan:

**Alur Trafik Pengguna:**
```mermaid
flowchart TD
    A(["🌐 Client / Browser"]) -->|HTTP Port 80| B["🛡️ Nginx (Reverse Proxy)"]
    B -->|Proxy Pass 127.0.0.1:8000| C["⚙️ Python Flask + Gunicorn"]
    C -->|Loopback 127.0.0.1:3306| D[("🗄️ MariaDB Database")]

    style A fill:#1e293b,stroke:#38bdf8,stroke-width:2px,color:#fff
    style B fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#fff
    style C fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff
    style D fill:#581c87,stroke:#c084fc,stroke-width:2px,color:#fff
```

* **Presentation Tier (Reverse Proxy):** Nginx mendengarkan permintaan publik pada `Port 80` dan meneruskannya secara internal ke aplikasi backend.
* **Application Tier (Backend Service):** Aplikasi Python Flask berjalan di `127.0.0.1:8000` di bawah manajemen `systemd` menggunakan akun sistem non-root (`webapp`) dengan fitur *kernel sandboxing*.
* **Data Tier (Database):** MariaDB diisolasi sepenuhnya agar hanya menerima koneksi lokal (`127.0.0.1:3306`) tanpa eksposur ke jaringan luar.
* **Security Hardening:** UFW Firewall diaktifkan dengan kebijakan *default deny incoming* dan hanya mengizinkan akses HTTP (`Port 80`) serta SSH (`Port 22`).

---

## ⚙️ 2. Alur Otomasi Deployment (`deploy.sh`)

```mermaid
flowchart TD
    S1(["1. Setup OS, User Non-Root & UFW Firewall"]) --> S2["2. Instalasi & Konfigurasi MariaDB"]
    S2 --> S3["3. Setup Virtual Environment Python & Nginx"]
    S3 --> S4["4. Aktivasi Service systemd (Sandboxing)"]
    S4 --> S5(["✅ 5. Verifikasi Health Check (Exit 0)"])

    style S1 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S2 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S3 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S4 fill:#312e81,stroke:#818cf8,stroke-width:2px,color:#fff
    style S5 fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff
```

---

## 📁 3. Struktur Direktori Repositori

```text
sistemoperasikelompok6/
├── app/                # Kode sumber aplikasi web Python Flask
├── configs/            # Konfigurasi server Nginx Reverse Proxy
├── scripts/            # Skrip Bash otomasi setup sistem, database, dan firewall
├── systemd/            # Definisi service unit systemd dengan sandboxing
├── tests/              # Skrip pengujian otomatis (health_check.sh)
├── deploy.sh           # Skrip orkestrasi deployment utama (zero-touch)
├── env.example         # Template variabel konfigurasi environment
└── README.md           # Dokumentasi utama proyek
```

---

## 🚀 4. Panduan Instalasi & Pengujian

1. **Clone Repositori:**
   ```bash
   git clone [https://github.com/sllwaa135/sistemoperasikelompok6.git](https://github.com/sllwaa135/sistemoperasikelompok6.git)
   cd sistemoperasikelompok6
   ```

2. **Jalankan Otomasi Deployment:**
   ```bash
   chmod +x deploy.sh
   sudo ./deploy.sh
   ```

3. **Verifikasi Status Layanan (`Health Check`):**
   ```bash
   chmod +x tests/health_check.sh
   sudo ./tests/health_check.sh
   ```
   Pastikan seluruh komponen (Nginx, Flask service, MariaDB, dan UFW) berstatus aktif dan menghasilkan kode keluaran **`Exit 0`**.
