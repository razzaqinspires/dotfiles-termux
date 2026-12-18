# ── Locale UTF-8 ──
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

# ── Prompt: Starship minimalis Catppuccin ──
eval "$(starship init bash)"

# ── Dashboard saat sesi baru ──

# ── Alias eza ──
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --group-directories-first --git'
alias la='eza -la --icons --group-directories-first --git'
alias lt='eza --tree --level=2 --icons'
alias lta='eza --tree --level=2 --icons -a'

# ── eza: warna Catppuccin Mocha ──
export EZA_ICON_SPACING=2
export EZA_COLORS="ur=38;2;166;227;161:uw=38;2;249;226;175:ux=38;2;166;227;161:ue=38;2;166;227;161:gr=38;2;166;227;161:gw=38;2;249;226;175:gx=38;2;166;227;161:tr=38;2;166;227;161:tw=38;2;249;226;175:tx=38;2;166;227;161:sn=38;2;249;226;175:sb=38;2;203;166;247:uu=38;2;108;112;134:un=38;2;249;226;175:da=38;2;205;214;244:in=38;2;137;180;250:lp=38;2;166;227;161:cc=38;2;243;139;168:ex=38;2;166;227;161:fi=38;2;205;214;244:di=38;2;137;180;250:ln=38;2;148;226;213:pi=38;2;249;226;175:so=38;2;243;139;168:bd=38;2;249;226;175:cd=38;2;249;226;175:or=38;2;243;139;168:mi=38;2;148;226;213:no=38;2;108;112;134"

# ── bat: pengganti cat ──
export BAT_THEME="Catppuccin Mocha"
export BAT_STYLE="numbers,changes,header,grid"
export BAT_PAGER="less -R"
alias cat='bat --paging=never'
alias catn='bat --style=plain --paging=never'

# ── bat sebagai colorizer man & help ──
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

export PATH="$HOME/.cargo/bin:$PATH"

# ══════════════════════════════════════════
# ── Navigasi cepat ──
# ══════════════════════════════════════════
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'

# ══════════════════════════════════════════
# ── Git shortcuts ──
# ══════════════════════════════════════════
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit -m'
alias gca='git commit --amend -m'
alias gp='git push'
alias gpl='git pull'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -15'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gb='git branch'
alias gst='git stash'
alias gstp='git stash pop'
alias grm='git rm'

# ══════════════════════════════════════════
# ── Sistem & info ──
# ══════════════════════════════════════════
alias df='df -h'
alias du='du -sh'
alias free='free -h'
alias psg='ps aux | grep -i'
alias ports='netstat -tulanp 2>/dev/null | grep LISTEN'
alias path='echo $PATH | tr ":" "\n"'

# ══════════════════════════════════════════
# ── Jaringan ──
# ══════════════════════════════════════════
alias myip='curl -s ifconfig.me && echo'
alias pingg='ping -c 4 google.com'

# ══════════════════════════════════════════
# ── Reload config tanpa restart ──
# ══════════════════════════════════════════
alias reload="NEXUS_NO_ANIM=1 source ~/.bashrc && echo \"✓ .bashrc reloaded\""

# ══════════════════════════════════════════
# ── grep berwarna Catppuccin Mocha ──
# ══════════════════════════════════════════
export GREP_COLOR='38;2;243;139;168'
export GREP_COLORS='ms=38;2;243;139;168:mc=38;2;249;226;175:sl=:cx=:fn=38;2;137;180;250:ln=38;2;249;226;175:bn=38;2;249;226;175:se=38;2;148;226;213'
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# Tambah ke .bashrc
export RIPGREP_CONFIG_PATH=~/.ripgreprc

# ── fzf: fuzzy finder ──
# Muat keybindings (CTRL+R, CTRL+T, ALT+C)
[ -f "$PREFIX/share/fzf/key-bindings.bash" ] && source "$PREFIX/share/fzf/key-bindings.bash"

# Tema Catppuccin Mocha untuk fzf
export FZF_DEFAULT_OPTS=" \
--color=fg:#CDD6F4,bg:#1E1E2E,hl:#F38BA8 \
--color=fg+:#CDD6F4,bg+:#313244,hl+:#F38BA8 \
--color=info:#CBA6F7,prompt:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,spinner:#F5E0DC,header:#F38BA8"

# Pratinjau isi file dengan bat (jika sudah terinstal)
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --line-range :50 {} 2>/dev/null || cat {}'"

# Pratinjau direktori dengan eza saat memilih folder
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=1 --icons --color=always {}'"
alias matrix='cosmostrix'
export PATH="$HOME/.local/bin:$PATH"
# test sync Fri Dec 11 11:11:25 WIB 2026
# auto test Fri Dec 11 11:11:56 WIB 2026
# Tes otomatis: Fri Dec 11 11:15:11 WIB 2026

# ── Zoxide (Smart CD) ──
eval "$(zoxide init bash --cmd z)"

# ── Btop Theme ──
export BTOP_THEME="catppuccin_mocha"

# ── Advanced TUI Tools ──
alias fm='yazi'       # File Manager
alias lg='lazygit'    # Git Visual UI

# ── Tmux & Cava ──
alias tm='tmux attach || tmux'
alias viz='cava'

# ── Media Downloader (yt-dlp) ──
alias dl-video='yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" -o "%(title)s.%(ext)s"'
alias dl-musik='yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%(title)s.%(ext)s"'
export PATH="$HOME/go/bin:$PATH"
source $PREFIX/etc/profile.d/start-services.sh

# ── Local Web Server ──
alias serve='python -m http.server 8080'

# ══════════════════════════════════════════
# ── Auto-Track Packages (DevOps Magic) ──
# ══════════════════════════════════════════
# ══════════════════════════════════════════
# ── Smart Gatekeeper (Context-Aware Tracker) ──
# ══════════════════════════════════════════
pkg() {
    command pkg "$@"
    local status=$?
    
    # Cek jika sukses, perintahnya 'install', dan sesi ini interaktif
    if [ $status -eq 0 ] && [ "$1" = "install" ] && [[ $- == *i* ]]; then
        shift
        for p in "$@"; do
            # Abaikan flag -y, -f, dll
            if [[ ! "$p" =~ ^- ]]; then
                local list_file="$HOME/dotfiles/packages-termux.txt"
                if [ -f "$list_file" ]; then
                    # Jika belum ada di daftar
                    if ! grep -qx "$p" "$list_file"; then
                        echo -e "\n\e[36m[Gatekeeper] Paket '$p' terinstal.\e[0m"
                        read -p "Apakah ini bagian dari setup Terminal Utama? (y/N): " confirm
                        if [[ "$confirm" =~ ^[Yy]$ ]]; then
                            echo "$p" >> "$list_file"
                            echo -e "\e[32m✓ '$p' ditambahkan ke packages-termux.txt (Core)\e[0m"
                        else
                            echo -e "\e[33m✗ '$p' diabaikan (Dianggap paket proyek/prototipe)\e[0m"
                        fi
                    fi
                fi
            fi
        done
    fi
}
alias ai-config='nano ~/dotfiles/ai-agent/config.json'

# ══════════════════════════════════════════
# ── NEXUS Chat & Typo Interceptor ──
# ══════════════════════════════════════════
command_not_found_handle() {
    local query="$*"

    # Jika mengandung karakter pipa/redirect, anggap error bash biasa
    if [[ "$query" =~ [\|\>\&\<] ]]; then
        echo "bash: $1: command not found"
        return
    fi

    # Panggil Otak Pendeteksi Typo + Chat NEXUS
    python3 ~/dotfiles/ai-agent/typo_handler.py "$query"
}

# ══════════════════════════════════════════
# ── NEXUS Chat & Typo Interceptor (v2) ──
# ══════════════════════════════════════════
command_not_found_handle() {
    local query="$*"

    # Abaikan jika ada karakter pipa/redirect
    if [[ "$query" =~ [\|\>\&\<] ]]; then
        echo "bash: $1: command not found"
        return
    fi

    # Cek apakah gum terinstal
    if ! command -v gum &> /dev/null; then
        echo -e "\e[33m[System] Perintah '$1' tidak ditemukan. (Install 'gum' untuk fitur koreksi otomatis)\e[0m"
        return
    fi

    # Panggil Otak Pendeteksi Typo + Chat NEXUS
    python3 ~/dotfiles/ai-agent/typo_handler.py "$query"
}

# ── NEXUS Autonomous Listener (silent) ──
if [ -f ~/.local/bin/nexus-listen ]; then
    (nohup ~/.local/bin/nexus-listen >/dev/null 2>&1 &) &
fi


# ── NEXUS HUD ──
__nexus_count() { ~/.local/bin/nexus-count >/dev/null 2>&1; }
__nexus_hud_reset() {
    printf '\0337\033[9;999r\0338'
}
PROMPT_COMMAND="__nexus_count; __nexus_hud_reset"

# Override clear → re-init HUD
alias clear='nexus-hud init'

# Trap EXIT: sync + stop HUD daemon
__nexus_on_exit() {
    ~/.local/bin/sync-dots >/dev/null 2>&1 &
    nexus-hud stop >/dev/null 2>&1
}
trap __nexus_on_exit EXIT

# Jangan jalankan dashboard di setiap source (hanya shell baru)
fi

# ── NEXUS HUD (single init per shell) ──
if [ -t 1 ] && [ -z "$__NEXUS_HUD_LOADED" ]; then
    __NEXUS_HUD_LOADED=1
    ~/.local/bin/nexus-hud init
fi

__nexus_count() { ~/.local/bin/nexus-count >/dev/null 2>&1; }
__nexus_hud_reset() { printf '\0337\033[9;999r\0338'; }
PROMPT_COMMAND="__nexus_count; __nexus_hud_reset"

alias clear='nexus-hud init'

__nexus_on_exit() {
    ~/.local/bin/sync-dots >/dev/null 2>&1 &
    nexus-hud stop >/dev/null 2>&1
}
trap __nexus_on_exit EXIT

# ── NEXUS HUD (single init per shell) ──
if [ -t 1 ] && [ -z "$__NEXUS_HUD_LOADED" ]; then
    __NEXUS_HUD_LOADED=1
    ~/.local/bin/nexus-hud init
fi

__nexus_count() { ~/.local/bin/nexus-count >/dev/null 2>&1; }
__nexus_hud_reset() { printf '\0337\033[9;999r\0338'; }
PROMPT_COMMAND="__nexus_count; __nexus_hud_reset"

alias clear='nexus-hud init'

__nexus_on_exit() {
    ~/.local/bin/sync-dots >/dev/null 2>&1 &
    nexus-hud stop >/dev/null 2>&1
}
trap __nexus_on_exit EXIT
