# 🚀 Ultimate Termux Environment - Catppuccin Mocha Edition

Selamat datang di *setup* Termux kelas *Enterprise*! Repositori ini berisi konfigurasi lengkap untuk mengubah Termux biasa menjadi terminal futuristik yang cantik, cerdas, dan terotomatisasi.

![Theme](https://img.shields.io/badge/Theme-Catppuccin_Mocha-cba6f7?style=for-the-badge)
![Shell](https://img.shields.io/badge/Shell-Bash-89b4fa?style=for-the-badge)
![AI](https://img.shields.io/badge/AI_Integrated-tgpt-a6e3a1?style=for-the-badge)

---

## ✨ Fitur Utama

### 🎨 1. Tampilan & UI/UX (Premium)
*   **Tema Warna**: Catppuccin Mocha (#1E1E2E) yang lembut di mata.
*   **Font**: JetBrains Mono Nerd Font (mendukung ikon & ligatur).
*   **Prompt**: Starship minimalis dengan aksen warna yang selaras.
*   **Custom Dashboard**: Menampilkan RAM, CPU, Jam, dan Tanggal Hijriah otomatis saat sesi baru dibuka.

### ⚡ 2. Produktivitas Modern (CLI)
*   `eza`: Pengganti `ls` dengan ikon folder dan warna.
*   `bat`: Pengganti `cat` dengan *syntax highlight* dan nomor baris.
*   `fzf`: Pencarian riwayat perintah (`CTRL+R`) dan file (`CTRL+T`) secara interaktif.
*   `zoxide`: Navigasi lompat folder super cepat (`z <nama_folder>`).
*   `tmux`: Terminal *multiplexer* (bisa *split-screen* dan sesi abadi).
*   `btop`: Monitor sistem visual (CPU, RAM, Jaringan).

### 🧠 3. Visual TUI & AI Integration
*   `yazi`: Manajer file visual (bisa *preview* gambar/kode, navigasi panah).
*   `lazygit`: UI visual untuk Git (commit, push, branch tanpa ngetik).
*   `tgpt`: Asisten AI (ChatGPT-like) di dalam terminal tanpa API Key.
*   `glow`: Pembaca file Markdown yang cantik.
*   `cava`: Visualizer musik/audio equalizer di terminal.
*   `cosmostrix`: Efek hujan Matrix sinematik kelas profesional.

### 📱 4. Android API & Otomatisasi
*   `termux-api`: Kontrol perangkat (Notifikasi HP, Cek Baterai/Suhu via `phone-stats`).
*   **Auto-Sync**: Setiap kali mengetik `exit`, konfigurasi otomatis di-backup ke GitHub.
*   **Web Dashboard**: Terintegrasi dengan Vercel untuk memantau riwayat commit secara *real-time* 24/7.

---

## 🛠️ Cara Restore (Jika Ganti HP / Reset)

Jika kamu kehilangan perangkat atau melakukan *factory reset*, kamu tidak perlu melakukan *setup* dari nol. Cukup ikuti langkah ini:

1. Install Termux (dari F-Droid) dan buka.
2. Install Git dan buat SSH Key:
   `pkg install git openssh -y`
   `ssh-keygen -t ed25519 -C "termux-restore" -f ~/.ssh/id_ed25519 -N ""`
   `cat ~/.ssh/id_ed25519.pub`
3. Tambahkan *public key* tersebut ke **GitHub -> Settings -> SSH and GPG keys**.
4. Clone repositori ini dan jalankan script restorasi:
   `git clone git@github.com:razzaqinspires/dotfiles-termux.git ~/dotfiles`
   `bash ~/dotfiles/restore-dots`
5. Tutup dan buka kembali Termux. Semua konfigurasi, warna, alat, dan tampilan akan kembali seperti semula dalam hitungan menit!

---

## 📖 Cheat Sheet (Perintah Cepat)

| Perintah | Fungsi |
| :--- | :--- |
| `tgpt "Tanya AI"` | Bertanya ke Asisten AI langsung di terminal. |
| `fm` | Buka File Manager visual (`yazi`). |
| `lg` | Buka UI Git visual (`lazygit`). |
| `btop` | Buka Task Manager / Monitor Sistem. |
| `phone-stats` | Cek suhu & baterai HP + Notifikasi. |
| `sync-dots` | Backup manual konfigurasi ke GitHub. |
| `z <folder>` | Lompat cepat ke folder tujuan. |
| `glow README.md` | Baca dokumentasi ini di terminal. |
| `tmux` | Masuk ke mode *split-screen*. |

---
*Dibuat dengan ❤️ dan ☕ oleh [razzaqinspires](https://github.com/razzaqinspires).*
