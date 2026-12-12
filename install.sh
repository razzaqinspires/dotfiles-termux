#!/usr/bin/env bash
# =====================================================================
# 🚀 ULTIMATE DOTFILES AUTO-INSTALLER (Termux, Ubuntu, Debian, Linux)
# =====================================================================

# Warna untuk output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=====================================================${NC}"
echo -e "${BLUE}   Memulai Instalasi Lingkungan Terminal Ultimate    ${NC}"
echo -e "${BLUE}=====================================================${NC}"

# 1. DETEKSI SISTEM OPERASI
if [ -d "/data/data/com.termux" ]; then
    OS="termux"
    echo -e "${GREEN}[+] Sistem terdeteksi: Termux Android${NC}"
else
    OS="linux"
    echo -e "${GREEN}[+] Sistem terdeteksi: Linux (Ubuntu/Debian)${NC}"
fi

# 2. INSTALASI PAKET DASAR
echo -e "\n${YELLOW}[*] Memperbarui repositori dan menginstal paket dasar...${NC}"

if [ "$OS" = "termux" ]; then
    pkg update -y && pkg upgrade -y
    pkg install root-repo tur-repo -y
    pkg install git curl wget zsh starship eza bat fzf zoxide btop fastfetch tmux cava python golang rust ripgrep jq termux-api cronie termux-services neofetch -y
    # Font
    pkg install ttf-jetbrains-mono-nerd -y
else
    sudo apt update && sudo apt upgrade -y
    sudo apt install git curl wget zsh starship eza bat fzf zoxide btop fastfetch tmux cava python3 python3-pip golang rustc cargo ripgrep jq neofetch unzip fontconfig -y
fi

# 3. MEMBUAT STRUKTUR FOLDER
echo -e "\n${YELLOW}[*] Menyiapkan struktur folder...${NC}"
mkdir -p ~/.config ~/.local/bin ~/.termux/themes ~/.local/share/fonts

# 4. RESTORASI FILE KONFIGURASI
echo -e "\n${YELLOW}[*] Menyalin konfigurasi dotfiles...${NC}"
# Backup file lama jika ada
[ -f ~/.bashrc ] && mv ~/.bashrc ~/.bashrc.bak
[ -f ~/.tmux.conf ] && mv ~/.tmux.conf ~/.tmux.conf.bak

cp ~/dotfiles/.bashrc ~/
cp ~/dotfiles/.config/starship.toml ~/.config/
cp ~/dotfiles/.termux/colors.properties ~/.termux/
cp ~/dotfiles/.termux/themes/*.properties ~/.termux/themes/ 2>/dev/null
cp ~/dotfiles/.termux_dashboard.sh ~/
cp ~/dotfiles/.ripgreprc ~/ 2>/dev/null
cp ~/dotfiles/.tmux.conf ~/ 2>/dev/null
cp ~/dotfiles/.local/bin/* ~/.local/bin/ 2>/dev/null
chmod +x ~/.local/bin/*

# 5. PENGATURAN FONT & TAMPILAN
echo -e "\n${YELLOW}[*] Mengatur font dan tampilan...${NC}"
if [ "$OS" = "termux" ]; then
    ln -sf $PREFIX/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf ~/.termux/font.ttf
    termux-setup-storage < /dev/null
    termux-reload-settings
else
    # Download font untuk Linux jika belum ada
    if [ ! -f ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf ]; then
        echo "Mengunduh Nerd Font untuk Linux..."
        wget -q https://github.com/ryanoasis/nerd-fonts/raw/master/patched-fonts/JetBrainsMono/Ligatures/Regular/JetBrainsMonoNerdFont-Regular.ttf -O ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf
        fc-cache -fv
    fi
fi

# 6. INSTALASI TOOLS KHUSUS
echo -e "\n${YELLOW}[*] Menginstal tools khusus (qrcp, tgpt, cosmostrix)...${NC}"

# Install qrcp via Go
if ! command -v qrcp &> /dev/null; then
    go install github.com/claudiodangelis/qrcp@latest
    echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.bashrc
fi

# Install tgpt
if [ "$OS" = "termux" ]; then
    pkg install tgpt -y
fi

# Install cosmostrix (khusus Termux aarch64)
if [ "$OS" = "termux" ] && [ ! -f "$PREFIX/bin/cosmostrix" ]; then
    curl -fLo /tmp/cosmo.tar.gz https://github.com/oxyzenQ-systems/cosmostrix/releases/download/v100.2.0/cosmostrix-v100.2.0-android-aarch64-native.tar.gz
    tar -xzf /tmp/cosmo.tar.gz -C /tmp
    find /tmp -name 'cosmostrix' -type f -exec install -m755 {} "$PREFIX/bin/cosmostrix" \;
    rm /tmp/cosmo.tar.gz
fi

# 7. PENGATURAN LAYANAN BACKGROUND (CRON & SSH)
echo -e "\n${YELLOW}[*] Mengaktifkan layanan background...${NC}"
if [ "$OS" = "termux" ]; then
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

# 8. SELESAI
echo -e "\n${GREEN}=====================================================${NC}"
echo -e "${GREEN}   🎉 INSTALASI SELESAI DENGAN SUKSES! 🎉            ${NC}"
echo -e "${GREEN}=====================================================${NC}"
echo -e "Silakan tutup dan buka kembali terminal kamu."
echo -e "Atau ketik: ${BLUE}source ~/.bashrc${NC}"
echo -e "Untuk melihat panduan, ketik: ${BLUE}glow ~/dotfiles/CHEATSHEET.md${NC}"
