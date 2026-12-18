#!/usr/bin/env bash
# =====================================================================
# 🚀 NEXUS DOTFILES — ULTIMATE ALL-IN-ONE INSTALLER (Termux & Linux)
# =====================================================================

GREEN='\033[0;32m'; BLUE='\033[0;34m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR" || exit 1

echo -e "${BLUE}═════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   NEXUS DOTFILES — ULTIMATE INSTALLER (Full Setup)  ${NC}"
echo -e "${BLUE}═════════════════════════════════════════════════════${NC}"

if [ -d "/data/data/com.termux" ]; then OS="termux"; else OS="linux"; fi
echo -e "${GREEN}[+] System: ${OS}${NC}"

# ── 1. SYSTEM PACKAGES ──
echo -e "\n${YELLOW}[*] 1/9 Installing base packages...${NC}"
if [ "$OS" = "termux" ]; then
    pkg update -y >/dev/null 2>&1
    pkg install root-repo tur-repo -y >/dev/null 2>&1
    while read -r raw_pkg; do
        pkg_name=$(echo "$raw_pkg" | cut -d'/' -f1 | xargs)
        [ -z "$pkg_name" ] && continue
        if ! dpkg -s "$pkg_name" >/dev/null 2>&1; then
            echo -e "  → $pkg_name"
            pkg install "$pkg_name" -y >/dev/null 2>&1 || echo -e "  ${RED}✗ $pkg_name${NC}"
        fi
    done < packages-termux.txt
else
    sudo apt update >/dev/null 2>&1
    while read -r raw_pkg; do
        pkg_name=$(echo "$raw_pkg" | cut -d'/' -f1 | xargs)
        [ -z "$pkg_name" ] && continue
        if ! dpkg -s "$pkg_name" >/dev/null 2>&1; then
            echo -e "  → $pkg_name"
            sudo apt install "$pkg_name" -y >/dev/null 2>&1 || echo -e "  ${RED}✗ $pkg_name${NC}"
        fi
    done < packages-linux.txt
fi

# ── 2. PYTHON AI STACK ──
if [ "$OS" = "termux" ]; then
    echo -e "\n${YELLOW}[*] 2/9 Setting up Python AI (termux-stt + whisper model)...${NC}"
    pip install --upgrade pip >/dev/null 2>&1
    pip install termux-stt ameva-runtime >/dev/null 2>&1
    echo -e "  → Downloading Whisper base model (141MB)..."
    termux-stt models download --model base >/dev/null 2>&1 || echo -e "  ${RED}✗ Model download skipped${NC}"
fi

# ── 3. SPECIAL BINARIES ──
echo -e "\n${YELLOW}[*] 3/9 Installing special binaries (qrcp, cosmostrix)...${NC}"
if ! command -v qrcp &> /dev/null; then
    go install github.com/claudiodangelis/qrcp@latest
    echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.bashrc
fi
if [ "$OS" = "termux" ] && [ ! -f "$PREFIX/bin/cosmostrix" ]; then
    mkdir -p "$HOME/.cache/cosmo"
    curl -sL -o "$HOME/.cache/cosmo/cosmo.tar.gz" https://github.com/oxyzenQ-systems/cosmostrix/releases/download/v100.2.0/cosmostrix-v100.2.0-android-aarch64-native.tar.gz
    tar -xzf "$HOME/.cache/cosmo/cosmo.tar.gz" -C "$HOME/.cache/cosmo"
    find "$HOME/.cache/cosmo" -name 'cosmostrix' -type f -exec install -m755 {} "$PREFIX/bin/cosmostrix" \;
    rm -rf "$HOME/.cache/cosmo"
fi

# ── 4. RESTORE CONFIGS ──
echo -e "\n${YELLOW}[*] 4/9 Restoring configuration files...${NC}"
mkdir -p ~/.config ~/.local/bin ~/.termux/themes ~/.local/share/fonts ~/.cache
[ -f ~/.bashrc ] && cp ~/.bashrc ~/.bashrc.bak_$(date +%s)
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak_$(date +%s)

cp .bashrc ~/
cp .tmux.conf ~/ 2>/dev/null
cp .config/starship.toml ~/.config/ 2>/dev/null
cp .termux/colors.properties ~/.termux/ 2>/dev/null
cp .termux/themes/*.properties ~/.termux/themes/ 2>/dev/null
cp .ripgreprc ~/ 2>/dev/null

[ -d ".local/bin" ] && cp -r .local/bin/* ~/.local/bin/ 2>/dev/null
[ -d "ai-agent" ] && mkdir -p ~/dotfiles/ai-agent && cp -r ai-agent/* ~/dotfiles/ai-agent/ 2>/dev/null
chmod +x ~/.local/bin/* 2>/dev/null

# ── 5. FONTS & DISPLAY ──
echo -e "\n${YELLOW}[*] 5/9 Configuring font & display...${NC}"
if [ "$OS" = "termux" ]; then
    ln -sf $PREFIX/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf ~/.termux/font.ttf 2>/dev/null
    termux-reload-settings 2>/dev/null
else
    if [ ! -f ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf ]; then
        wget -q https://github.com/ryanoasis/nerd-fonts/raw/master/patched-fonts/JetBrainsMono/Ligatures/Regular/JetBrainsMonoNerdFont-Regular.ttf -O ~/.local/share/fonts/JetBrainsMonoNerdFont-Regular.ttf
        fc-cache -fv >/dev/null 2>&1
    fi
fi

# ── 6. SERVICES (Cron) ──
if [ "$OS" = "termux" ]; then
    echo -e "\n${YELLOW}[*] 6/9 Enabling background services (cron)...${NC}"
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

# ── 7. NEXUS CONSCIOUSNESS ──
echo -e "\n${YELLOW}[*] 7/9 Setting up NEXUS Consciousness...${NC}"
mkdir -p ~/dotfiles/ai-agent
[ -f ~/dotfiles/ai-agent/config.json ] || echo '{"name":"Razzaq","style":"Jarvis"}' > ~/dotfiles/ai-agent/config.json
(crontab -l 2>/dev/null | grep -v "senses.py" | grep -v "dream.sh"; \
 echo "0 * * * * python3 $HOME/dotfiles/ai-agent/senses.py >/dev/null 2>&1 && bash $HOME/dotfiles/ai-agent/dream.sh >/dev/null 2>&1") | crontab -

# ── 8. HUD & TMUX INTEGRATION ──
echo -e "\n${YELLOW}[*] 8/9 Configuring HUD & tmux...${NC}"
if [ "$OS" = "termux" ]; then
    # Pastikan auto-tmux + nexus-resize ada
    if ! grep -q "NEXUS_SESSION=" ~/.bashrc 2>/dev/null; then
        echo -e "  ${RED}⚠ .bashrc version may be outdated (check tmux/HUD config)${NC}"
    fi
    # Verify helper scripts executable
    for f in nexus-hud-pane nexus-hud-wrapper nexus-resize nexus-count; do
        [ -f ~/.local/bin/$f ] && chmod +x ~/.local/bin/$f 2>/dev/null
    done
fi

# ── 9. STORAGE PERMISSION ──
if [ "$OS" = "termux" ]; then
    echo -e "\n${YELLOW}[*] 9/9 Requesting storage permission...${NC}"
    termux-setup-storage -y >/dev/null 2>&1
fi

echo -e "\n${GREEN}═════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   🎉 INSTALLATION COMPLETE! 🎉                      ${NC}"
echo -e "${GREEN}═════════════════════════════════════════════════════${NC}"
echo -e "Final step: ${BLUE}source ~/.bashrc${NC} atau tutup-buka Termux."
echo -e "Cheat sheet: ${BLUE}glow ~/dotfiles/CHEATSHEET.md${NC}"
