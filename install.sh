#!/usr/bin/env bash
# =====================================================================
# 🚀 ULTIMATE DOTFILES AUTO-INSTALLER (Termux, Ubuntu, Debian, Linux)
# =====================================================================

GREEN='\033[0;32m'; BLUE='\033[0;34m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR" || exit 1

echo -e "${BLUE}=====================================================${NC}"
echo -e "${BLUE}   Memulai Instalasi Lingkungan Terminal Ultimate    ${NC}"
echo -e "${BLUE}=====================================================${NC}"

# 1. DETEKSI OS
if [ -d "/data/data/com.termux" ]; then
    OS="termux"
    echo -e "${GREEN}[+] Sistem terdeteksi: Termux Android${NC}"
else
    OS="linux"
    echo -e "${GREEN}[+] Sistem terdeteksi: Linux (Ubuntu/Debian)${NC}"
fi

# 2. INSTALASI PAKET DASAR (Hanya yang belum terinstal)
echo -e "\n${YELLOW}[*] Memeriksa dan menginstal paket yang belum ada...${NC}"

if [ "$OS" = "termux" ]; then
    pkg update -y >/dev/null 2>&1
    pkg install root-repo tur-repo -y >/dev/null 2>&1
    
    while read -r raw_pkg; do
        # SANITASI: Ambil hanya nama paket sebelum garis miring (/) 
        pkg_name=$(echo "$raw_pkg" | cut -d'/' -f1 | xargs)
        
        # Abaikan baris kosong atau karakter sampah
        [ -z "$pkg_name" ] && continue
        [[ "$pkg_name" == "Listing..." || "$pkg_name" == "Done" ]] && continue
        
        # Cek apakah paket sudah terinstal
        if ! dpkg -s "$pkg_name" >/dev/null 2>&1; then
            echo -e "  ${YELLOW}→ Menginstal:${NC} $pkg_name"
            pkg install "$pkg_name" -y >/dev/null 2>&1 || echo -e "  ${RED}  ✗ Gagal:${NC} $pkg_name (Lewati)"
        fi
    done < packages-termux.txt
else
    sudo apt update >/dev/null 2>&1
    while read -r raw_pkg; do
        pkg_name=$(echo "$raw_pkg" | cut -d'/' -f1 | xargs)
        [ -z "$pkg_name" ] && continue
        
        if ! dpkg -s "$pkg_name" >/dev/null 2>&1; then
            echo -e "  ${YELLOW}→ Menginstal:${NC} $pkg_name"
            sudo apt install "$pkg_name" -y >/dev/null 2>&1 || echo -e "  ${RED}  ✗ Gagal:${NC} $pkg_name (Lewati)"
        fi
    done < packages-linux.txt
fi

# 3. STRUKTUR FOLDER
echo -e "\n${YELLOW}[*] Menyiapkan struktur folder...${NC}"
mkdir -p ~/.config ~/.local/bin ~/.termux/themes ~/.local/share/fonts ~/.cache

# 4. RESTORASI FILE KONFIGURASI
echo -e "\n${YELLOW}[*] Menyalin konfigurasi dotfiles...${NC}"
[ -f ~/.bashrc ] && mv ~/.bashrc ~/.bashrc.bak
[ -f ~/.tmux.conf ] && mv ~/.tmux.conf ~/.tmux.conf.bak

cp .bashrc ~/
cp .config/starship.toml ~/.config/ 2>/dev/null
cp .termux/colors.properties ~/.termux/ 2>/dev/null
cp .termux/themes/*.properties ~/.termux/themes/ 2>/dev/null
cp .termux_dashboard.sh ~/ 2>/dev/null
cp .ripgreprc ~/ 2>/dev/null
cp .tmux.conf ~/ 2>/dev/null

if [ -d ".local/bin" ]; then
    cp -r .local/bin/* ~/.local/bin/ 2>/dev/null
fi
if [ -d "ai-agent" ]; then
    mkdir -p ~/dotfiles/ai-agent
    cp -r ai-agent/* ~/dotfiles/ai-agent/ 2>/dev/null
fi
chmod +x ~/.local/bin/* 2>/dev/null

# 5. FONT & TAMPILAN
echo -e "\n${YELLOW}[*] Mengatur font dan tampilan...${NC}"
if [ "$OS" = "termux" ]; then
    ln -sf $PREFIX/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf ~/.termux/font.ttf 2>/dev/null
    termux-setup-storage -y >/dev/null 2>&1
    termux-reload-settings 2>/dev/null
else
    if [ ! -f ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf ]; then
        wget -q https://github.com/ryanoasis/nerd-fonts/raw/master/patched-fonts/JetBrainsMono/Ligatures/Regular/JetBrainsMonoNerdFont-Regular.ttf -O ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf
        fc-cache -fv >/dev/null 2>&1
    fi
fi

# 6. TOOLS KHUSUS (Go & Binary)
echo -e "\n${YELLOW}[*] Menginstal tools khusus (qrcp, cosmostrix)...${NC}"
if ! command -v qrcp &> /dev/null; then
    go install github.com/claudiodangelis/qrcp@latest
    echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.bashrc
fi

if [ "$OS" = "termux" ] && [ ! -f "$PREFIX/bin/cosmostrix" ]; then
    COSMO_DIR="$HOME/.cache/cosmostrix_install"
    mkdir -p "$COSMO_DIR"
    curl -sL -o "$COSMO_DIR/cosmo.tar.gz" https://github.com/oxyzenQ-systems/cosmostrix/releases/download/v100.2.0/cosmostrix-v100.2.0-android-aarch64-native.tar.gz
    tar -xzf "$COSMO_DIR/cosmo.tar.gz" -C "$COSMO_DIR"
    find "$COSMO_DIR" -name 'cosmostrix' -type f -exec install -m755 {} "$PREFIX/bin/cosmostrix" \;
    rm -rf "$COSMO_DIR"
fi

# 7. LAYANAN BACKGROUND (Cron)
if [ "$OS" = "termux" ]; then
    echo -e "\n${YELLOW}[*] Mengaktifkan layanan background...${NC}"
    source $PREFIX/etc/profile.d/start-services.sh 2>/dev/null
    mkdir -p $PREFIX/var/service/crond
    cat > $PREFIX/var/service/crond/run << 'CRON_EOF'
#!/data/data/com.termux/files/usr/bin/sh
exec 2>&1
exec crond -f -d 0
CRON_EOF
    chmod +x $PREFIX/var/service/crond/run
    sv-enable crond 2>/dev/null
    sv up crond 2>/dev/null
fi

# 8. NEXUS CONSCIOUSNESS
echo -e "\n${YELLOW}[*] Menyiapkan NEXUS Consciousness...${NC}"
mkdir -p ~/dotfiles/ai-agent
[ -f ~/dotfiles/ai-agent/config.json ] || echo '{"name":"Razzaq","style":"Jarvis"}' > ~/dotfiles/ai-agent/config.json
(crontab -l 2>/dev/null | grep -v "senses.py" | grep -v "dream.sh"; echo "0 * * * * python3 $HOME/dotfiles/ai-agent/senses.py >/dev/null 2>&1 && bash $HOME/dotfiles/ai-agent/dream.sh >/dev/null 2>&1") | crontab -

echo -e "\n${GREEN}=====================================================${NC}"
echo -e "${GREEN}   🎉 INSTALASI SELESAI DENGAN SUKSES! 🎉            ${NC}"
echo -e "${GREEN}=====================================================${NC}"
echo -e "Silakan tutup dan buka kembali terminal kamu."
echo -e "Atau ketik: ${BLUE}source ~/.bashrc${NC}"
