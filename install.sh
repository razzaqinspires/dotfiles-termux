#!/usr/bin/env bash
# =====================================================================
# 🚀 ULTIMATE DOTFILES AUTO-INSTALLER (Termux, Ubuntu, Debian, Linux)
# =====================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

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

# 2. INSTALASI PAKET DASAR (Membaca dari file list)
echo -e "\n${YELLOW}[*] Memperbarui repositori dan menginstal paket dasar...${NC}"

if [ "$OS" = "termux" ]; then
    pkg update -y && pkg upgrade -y
    pkg install root-repo tur-repo -y
    # Loop membaca dari packages-termux.txt
    while read -r pkg_name; do
        [ -z "$pkg_name" ] && continue
        pkg install "$pkg_name" -y
    done < packages-termux.txt
else
    sudo apt update && sudo apt upgrade -y
    # Loop membaca dari packages-linux.txt
    while read -r pkg_name; do
        [ -z "$pkg_name" ] && continue
        sudo apt install "$pkg_name" -y
    done < packages-linux.txt
fi

# 3. MEMBUAT STRUKTUR FOLDER
echo -e "\n${YELLOW}[*] Menyiapkan struktur folder...${NC}"
mkdir -p ~/.config ~/.local/bin ~/.termux/themes ~/.local/share/fonts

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
cp .local/bin/* ~/.local/bin/ 2>/dev/null
chmod +x ~/.local/bin/*

# 5. PENGATURAN FONT & TAMPILAN
echo -e "\n${YELLOW}[*] Mengatur font dan tampilan...${NC}"
if [ "$OS" = "termux" ]; then
    ln -sf $PREFIX/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf ~/.termux/font.ttf 2>/dev/null
    termux-setup-storage < /dev/null
    termux-reload-settings
else
    if [ ! -f ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf ]; then
        echo "Mengunduh Nerd Font untuk Linux..."
        wget -q https://github.com/ryanoasis/nerd-fonts/raw/master/patched-fonts/JetBrainsMono/Ligatures/Regular/JetBrainsMonoNerdFont-Regular.ttf -O ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf
        fc-cache -fv
    fi
fi

# 6. INSTALASI TOOLS KHUSUS (Go & Binary)
echo -e "\n${YELLOW}[*] Menginstal tools khusus (qrcp, cosmostrix)...${NC}"
if ! command -v qrcp &> /dev/null; then
    go install github.com/claudiodangelis/qrcp@latest
    echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.bashrc
fi

if [ "$OS" = "termux" ] && [ ! -f "$PREFIX/bin/cosmostrix" ]; then
    curl -fLo /tmp/cosmo.tar.gz https://github.com/oxyzenQ-systems/cosmostrix/releases/download/v100.2.0/cosmostrix-v100.2.0-android-aarch64-native.tar.gz
    tar -xzf /tmp/cosmo.tar.gz -C /tmp
    find /tmp -name 'cosmostrix' -type f -exec install -m755 {} "$PREFIX/bin/cosmostrix" \;
    rm /tmp/cosmo.tar.gz
fi

# 7. PENGATURAN LAYANAN BACKGROUND (CRON)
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

echo -e "\n${GREEN}=====================================================${NC}"
echo -e "${GREEN}   🎉 INSTALASI SELESAI DENGAN SUKSES! 🎉            ${NC}"
echo -e "${GREEN}=====================================================${NC}"
echo -e "Silakan tutup dan buka kembali terminal kamu."
echo -e "Atau ketik: ${BLUE}source ~/.bashrc${NC}"

# 9. SETUP NEXUS CONSCIOUSNESS + DREAM ENGINE
if [ "$OS" = "termux" ]; then
    echo -e "${YELLOW}[*] Menyiapkan detak jantung NEXUS...${NC}"
    mkdir -p ~/dotfiles/ai-agent
    [ -f ~/dotfiles/ai-agent/config.json ] || echo '{"name":"User","style":"Jarvis"}' > ~/dotfiles/ai-agent/config.json
    (crontab -l 2>/dev/null | grep -v heartbeat.sh; echo "0 * * * * bash ~/dotfiles/ai-agent/heartbeat.sh >/dev/null 2>&1") | crontab -
    echo -e "${GREEN}✓ NEXUS heartbeat aktif (setiap 1 jam)${NC}"
fi

if [ "$OS" = "termux" ]; then
    echo -e "${YELLOW}[*] Menyiapkan detak jantung + dream engine NEXUS...${NC}"
    mkdir -p ~/dotfiles/ai-agent
    [ -f ~/dotfiles/ai-agent/config.json ] || echo '{"name":"User","style":"Jarvis"}' > ~/dotfiles/ai-agent/config.json
    (crontab -l 2>/dev/null | grep -v "dream.sh"; echo "0 * * * * bash ~/dotfiles/ai-agent/dream.sh >/dev/null 2>&1") | crontab -
    echo -e "${GREEN}✓ NEXUS consciousness aktif${NC}"
fi
