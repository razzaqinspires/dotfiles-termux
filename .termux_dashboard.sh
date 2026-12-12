#!/data/data/com.termux/files/usr/bin/bash

# ── Catppuccin Mocha ──
M=$'\e[38;2;203;166;247m'; G=$'\e[38;2;166;227;161m'
Y=$'\e[38;2;249;226;175m'; T=$'\e[38;2;205;214;244m'
D=$'\e[38;2;88;91;112m';   B=$'\e[1m'
R=$'\e[0m'

# Garis pemisah
SEP="${D}$(printf '─%.0s' $(seq 1 62))${R}"

# ── 1. NEXUS Consciousness Header ──
python3 ~/dotfiles/ai-agent/agent.py 2>/dev/null

# ── 2. Kumpulkan Data ──
NOW=$(date '+%H:%M')

# Cuaca (cache 10 menit agar instan)
WF="$HOME/.cache/weather.txt"
[ ! -f "$WF" ] || [ $(( $(date +%s) - $(stat -c %Y "$WF") )) -gt 600 ] && \
  (curl -s --max-time 4 "wttr.in/?format=%C+%t" > "$WF" 2>/dev/null &)
WEATHER=$(cat "$WF" 2>/dev/null | sed 's/+/ /g' | head -c 20)
[ -z "$WEATHER" ] && WEATHER="..."

# Hijriah
HIJRI=$(hijri 2>/dev/null | tr -s '\n' ' ' | sed -E 's/ [0-9]{2}:[0-9]{2}(:[0-9]{2})?//; s/ +$//' | head -c 20)

# Battery (cache 30 detik)
BF="$HOME/.cache/battery.json"
if [ ! -f "$BF" ] || [ $(( $(date +%s) - $(stat -c %Y "$BF") )) -gt 30 ]; then
  timeout 2 termux-battery-status > "$BF" 2>/dev/null &
fi
if [ -s "$BF" ] && python3 -c "import json,sys; json.load(open('$BF'))" 2>/dev/null; then
  BAT_PCT=$(python3 -c "import json; print(json.load(open('$BF')).get('percentage',0))")
  BAT_TEMP=$(python3 -c "import json; print(json.load(open('$BF')).get('temperature',0))")
  BAT_STAT=$(python3 -c "import json; print(json.load(open('$BF')).get('status','?'))")
  BAT_HEL=$(python3 -c "import json; print(json.load(open('$BF')).get('health','?'))")
  BAT_VOLT=$(python3 -c "import json; v=json.load(open('$BF')).get('voltage',0); print(f'{v/1000:.2f}V')")
else
  BAT_PCT="?"; BAT_TEMP="?"; BAT_STAT="?"; BAT_HEL="?"; BAT_VOLT="?"
fi

# CPU Temp (thermal zone)
CT_RAW=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1)
if [ -n "$CT_RAW" ]; then CPU_TEMP=$((CT_RAW/1000))°C; else CPU_TEMP="N/A"; fi

# RAM
RAM=$(free -h | awk 'NR==2 {printf "%s/%s (%.0f%%)", $3, $2, $3/$2*100}')
# RAM menggunakan free -h yang formatnya -/+... kita pakai cara lain:
RAM=$(free -m | awk 'NR==2 {printf "%.1f/%.1fG (%.0f%%)", $3/1024, $2/1024, $3/$2*100}')

# CPU
CPU_MDL=$(grep -m1 -E 'model name|Hardware' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | xargs | head -c 25)
[ -z "$CPU_MDL" ] && CPU_MDL="Unknown"

# Uptime
UP=$(uptime | sed -E 's/.*up (.*),.*user.*/\1/' | head -c 15)

# Network
IP_L=$(ip route get 1 2>/dev/null | awk '{print $7; exit}' | head -c 15)
[ -z "$IP_L" ] && IP_L="N/A"
PF="$HOME/.cache/public_ip.txt"
[ ! -f "$PF" ] || [ $(( $(date +%s) - $(stat -c %Y "$PF") )) -gt 3600 ] && \
  (curl -s --max-time 3 ifconfig.me > "$PF" 2>/dev/null &)
IP_P=$(cat "$PF" 2>/dev/null | head -c 15)
[ -z "$IP_P" ] && IP_P="..."

# Stats
SF="$HOME/.cache/nexus_stats.json"
CMD_N=0; AI_N=0
if [ -f "$SF" ]; then
  CMD_N=$(python3 -c "import json; print(json.load(open('$SF')).get('commands',0))" 2>/dev/null)
  AI_N=$(python3 -c "import json; print(json.load(open('$SF')).get('ai_replies',0))" 2>/dev/null)
fi
SESS=$(python3 -c "import json,os; print(json.load(open(os.path.expanduser('~/dotfiles/ai-agent/state.json'))).get('sessions',0))" 2>/dev/null)
[ -z "$SESS" ] && SESS=0

# ── 3. Render ──
line() {
  printf "  ${D}│${R} ${Y}%-9s${R} ${T}%-15s${R} ${D}│${R} ${Y}%-9s${R} ${T}%-14s${R}\n" "$1" "$2" "$3" "$4"
}
header() {
  printf "\n${SEP}\n"
  printf "  ${M}${B}▸ %-28s%s${R}\n" "$1" "${2:-}"
}

# Render Header
printf "\n${SEP}\n"
printf "  ${M}${B}◆ %s${R}  ${D}·${R} ${G}%s${R}  ${D}·${R} ${T}%s${R}\n" "SYSTEM DASHBOARD" "$NOW" "$(date '+%A, %d %b %Y')"
printf "${SEP}\n"

# Blok: SISTEM & JARINGAN
printf "\n  ${M}${B}SISTEM${R}                     ${M}${B}JARINGAN${R}\n"
line "Uptime"  "${UP:0:15}"          "IP Lokal"  "$IP_L"
line "Cuaca"   "${WEATHER:0:15}"     "IP Publik" "$IP_P"
line "Hijriah" "${HIJRI:0:15}"       "Hostname"  "$(hostname | head -c 14)"
line "CPU"     "${CPU_MDL:0:15}"     "Gateway"   "$(ip route 2>/dev/null | awk '/default/{print $3; exit}' | head -c 14)"

# Blok: PERFORMA
printf "\n  ${M}${B}PERFORMA${R}                   ${M}${B}AKTIVITAS${R}\n"
line "RAM"     "${RAM:0:15}"         "Commands"  "$CMD_N"
line "CPU °C"  "${CPU_TEMP:0:15}"    "AI Reply"  "$AI_N"
line "Load"    "$(cat /proc/loadavg | awk '{print $1}')" "Sesi" "$SESS"
line "Proses"  "$(ps aux 2>/dev/null | wc -l)" "Shell" "bash"

# Blok: BATERAI
printf "\n  ${M}${B}BATERAI${R}                    ${M}${B}STATUS SISTEM${R}\n"
line "Level"   "${BAT_PCT}%"          "Kernel"    "$(uname -r | head -c 14)"
line "Suhu"    "${BAT_TEMP}°C"        "Arch"      "$(uname -m)"
line "Status"  "${BAT_STAT:0:15}"     "Terminal"  "$(echo $TERM | head -c 14)"
line "Health"  "${BAT_HEL:0:15}"      "Timezone"  "$(date +%Z | head -c 14)"
line "Voltage" "$BAT_VOLT"            "Locale"    "${LANG:0:14}"

printf "\n${SEP}\n\n"
