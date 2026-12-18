#!/data/data/com.termux/files/usr/bin/bash
# ═══════════════════════════════════════════════════════════════════
# NEXUS dotfiles .bashrc — clean, repaired, production
# ═══════════════════════════════════════════════════════════════════

# ── Locale ──
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

# ── PATH ──
export PATH="$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH"

# ── Starship prompt ──
if command -v starship &>/dev/null; then
    eval "$(starship init bash)"
fi

# ── eza (ls) ──
export EZA_ICON_SPACING=2
export EZA_COLORS="ur=38;2;166;227;161:uw=38;2;249;226;175:ux=38;2;166;227;161:ue=38;2;166;227;161:gr=38;2;166;227;161:gw=38;2;249;226;175:gx=38;2;166;227;161:tr=38;2;166;227;161:tw=38;2;249;226;175:tx=38;2;166;227;161:sn=38;2;249;226;175:sb=38;2;203;166;247:uu=38;2;108;112;134:un=38;2;249;226;175:da=38;2;205;214;244:in=38;2;137;180;250:lp=38;2;166;227;161:cc=38;2;243;139;168:ex=38;2;166;227;161:fi=38;2;205;214;244:di=38;2;137;180;250:ln=38;2;148;226;213:pi=38;2;249;226;175:so=38;2;243;139;168:bd=38;2;249;226;175:cd=38;2;249;226;175:or=38;2;243;139;168:mi=38;2;148;226;213:no=38;2;108;112;134"

alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --group-directories-first --git'
alias la='eza -la --icons --group-directories-first --git'
alias lt='eza --tree --level=2 --icons'
alias lta='eza --tree --level=2 --icons -a'

# ── bat (cat) ──
export BAT_THEME="Catppuccin Mocha"
export BAT_STYLE="numbers,changes,header,grid"
export BAT_PAGER="less -R"
alias cat='bat --paging=never'
alias catn='bat --style=plain --paging=never'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# ── grep ──
export GREP_COLOR='38;2;243;139;168'
export GREP_COLORS='ms=38;2;243;139;168:mc=38;2;249;226;175:sl=:cx=:fn=38;2;137;180;250:ln=38;2;249;226;175:bn=38;2;249;226;175:se=38;2;148;226;213'
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'
export RIPGREP_CONFIG_PATH=~/.ripgreprc

# ── fzf ──
[ -f "$PREFIX/share/fzf/key-bindings.bash" ] && source "$PREFIX/share/fzf/key-bindings.bash"
export FZF_DEFAULT_OPTS="--color=fg:#CDD6F4,bg:#1E1E2E,hl:#F38BA8 --color=fg+:#CDD6F4,bg+:#313244,hl+:#F38BA8 --color=info:#CBA6F7,prompt:#CBA6F7,pointer:#F5E0DC --color=marker:#B4BEFE,spinner:#F5E0DC,header:#F38BA8"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --line-range :50 {} 2>/dev/null || cat {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=1 --icons --color=always {}'"

# ── zoxide ──
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init bash --cmd z)"
fi

# ── btop ──
export BTOP_THEME="catppuccin_mocha"

# ── Navigation aliases ──
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'

# ── Git aliases ──
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit -m'
alias gca='git commit --amend -m'
alias gp='git pull --rebase -X theirs && git push'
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

# ── System aliases ──
alias df='df -h'
alias du='du -sh'
alias free='free -h'
alias psg='ps aux | grep -i'
alias ports='netstat -tulanp 2>/dev/null | grep LISTEN'
alias path='echo $PATH | tr ":" "\n"'

# ── Network ──
alias myip='curl -s ifconfig.me && echo'
alias pingg='ping -c 4 google.com'

# ── Media ──
alias dl-video='yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" -o "%(title)s.%(ext)s"'
alias dl-musik='yt-dlp -x --audio-format mp3 --audio-quality 0 -o "%(title)s.%(ext)s"'

# ── Tools ──
alias fm='yazi'
alias lg='lazygit'
alias tm='tmux attach || tmux'
alias viz='cava'
alias matrix='cosmostrix'
alias serve='python -m http.server 8080'
alias dash='~/.termux_dashboard.sh'
alias ai-config='nano ~/dotfiles/ai-agent/config.json'
alias reload='source ~/.bashrc && echo "✓ .bashrc reloaded"'

# ── HUD (single init per shell) ──
if [ -t 1 ] && [ -z "$__NEXUS_HUD_LOADED" ]; then
    __NEXUS_HUD_LOADED=1
    if [ -x "$HOME/.local/bin/nexus-hud" ]; then
        "$HOME/.local/bin/nexus-hud" init
    fi
fi

__nexus_count() {
    if [ -x "$HOME/.local/bin/nexus-count" ]; then
        "$HOME/.local/bin/nexus-count" >/dev/null 2>&1
    fi
}

__nexus_hud_reset() {
    printf '\0337\033[9;999r\0338'
}

PROMPT_COMMAND="__nexus_count; __nexus_hud_reset"

alias clear='nexus-hud init'

__nexus_on_exit() {
    if [ -x "$HOME/.local/bin/sync-dots" ]; then
        "$HOME/.local/bin/sync-dots" >/dev/null 2>&1 &
    fi
    if [ -x "$HOME/.local/bin/nexus-hud" ]; then
        "$HOME/.local/bin/nexus-hud" stop >/dev/null 2>&1
    fi
}
trap __nexus_on_exit EXIT

# ── Package tracker (auto-track pkg install) ──
if [ -d "/data/data/com.termux" ]; then
    pkg() {
        command pkg "$@"
        local status=$?
        if [ $status -eq 0 ] && [ "$1" = "install" ] && [[ $- == *i* ]]; then
            shift
            for p in "$@"; do
                if [[ ! "$p" =~ ^- ]]; then
                    local list_file="$HOME/dotfiles/packages-termux.txt"
                    if [ -f "$list_file" ] && ! grep -qx "$p" "$list_file"; then
                        echo -e "\n\e[36m[Gatekeeper] '$p' terinstal.\e[0m"
                        read -p "Terminal Utama? (y/N): " confirm
                        if [[ "$confirm" =~ ^[Yy]$ ]]; then
                            echo "$p" >> "$list_file"
                            echo -e "\e[32m✓ '$p' ditambahkan.\e[0m"
                        fi
                    fi
                fi
            done
        fi
    }
fi
