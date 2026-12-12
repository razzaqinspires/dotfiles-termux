#!/data/data/com.termux/files/usr/bin/bash

M=$'\e[38;2;203;166;247m'; G=$'\e[38;2;166;227;161m'
Y=$'\e[38;2;249;226;175m'; T=$'\e[38;2;205;214;244m'
D=$'\e[38;2;88;91;112m';   B=$'\e[1m'; R=$'\e[0m'
SEP="${D}$(printf '─%.0s' $(seq 1 62))${R}"

python3 ~/dotfiles/ai-agent/agent.py 2>/dev/null
NOW=$(date '+%H:%M')

# Cache background fetches
curl -s --max-time 3 "wttr.in/?format=%C+%t" > "$HOME/.cache/weather.txt" 2>/dev/null &
curl -s --max-time 3 ifconfig.me > "$HOME/.cache/public_ip.txt" 2>/dev/null &
termux-battery-status > "$HOME/.cache/battery.json" 2>/dev/null &
wait

WEATHER=$(cat "$HOME/.cache/weather.txt" 2>/dev/null | sed 's/+/ /g' | head -c 20)
[ -z "$WEATHER" ] && WEATHER="N/A"
IP_P=$(cat "$HOME/.cache/public_ip.txt" 2>/dev/null | head -c 15)
[ -z "$IP_P" ] && IP_P="N/A"

# IP Lokal (Android-friendly)
IP_L=$(ifconfig 2>/dev/null | grep -E 'inet ' | grep -v '127.0.0.1' | awk '{print $2}' | head -n1)
[ -z "$IP_L" ] && IP_L="N/A"

# Gateway (multi-method)
GATEWAY=$(ip route show default 2>/dev/null | awk '{print $3; exit}')
[ -z "$GATEWAY" ] && GATEWAY=$(getprop dhcp.wlan0.gateway 2>/dev/null)
[ -z "$GATEWAY" ] && GATEWAY="N/A"

# Baterai — TANPA suffix (%) atau (°C) dari python
if [ -s "$HOME/.cache/battery.json" ]; then
  BAT=$(python3 -c "import json; d=json.load(open('$HOME/.cache/battery.json')); print(f\"{d.get('percentage',0)}|{d.get('temperature',0)}|{d.get('status','?')}|{d.get('health','?')}|{d.get('voltage',0)/1000:.2f}V\")" 2>/dev/null)
  IFS='|' read -r B_LVL B_TMP B_STS B_HLT B_VLT <<< "$BAT"
else
  B_LVL="?"; B_TMP="?"; B_STS="?"; B_HLT="?"; B_VLT="?"
fi

# CPU Temp
CT_RAW=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1)
[ -n "$CT_RAW" ] && CPU_TEMP="$((CT_RAW/1000))°C" || CPU_TEMP="N/A"

# Load
LOAD=$(uptime | awk -F'load average:' '{ print $2 }' | awk '{print $1}' | tr -d ',')
[ -z "$LOAD" ] && LOAD="N/A"

# CPU Model (Android: getprop)
CPU_MODEL=$(getprop ro.soc.model 2>/dev/null)
[ -z "$CPU_MODEL" ] && CPU_MODEL=$(getprop ro.hardware 2>/dev/null | tr '[:lower:]' '[:upper:]')
[ -z "$CPU_MODEL" ] && CPU_MODEL=$(getprop ro.product.board 2>/dev/null)
[ -z "$CPU_MODEL" ] && CPU_MODEL="Android SoC"

# Counters
CMD_N=0; AI_N=0; SESS=0
[ -f "$HOME/.cache/nexus_stats.json" ] && CMD_N=$(python3 -c "import json; print(json.load(open('$HOME/.cache/nexus_stats.json')).get('commands',0))" 2>/dev/null)
[ -f "$HOME/.cache/nexus_stats.json" ] && AI_N=$(python3 -c "import json; print(json.load(open('$HOME/.cache/nexus_stats.json')).get('ai_replies',0))" 2>/dev/null)
[ -f "$HOME/dotfiles/ai-agent/state.json" ] && SESS=$(python3 -c "import json; print(json.load(open('$HOME/dotfiles/ai-agent/state.json')).get('sessions',0))" 2>/dev/null)

line() {
  printf "  ${D}│${R} ${Y}%-9s${R} ${T}%-14s${R} ${D}│${R} ${Y}%-9s${R} ${T}%-13s${R}\n" "$1" "$2" "$3" "$4"
}

printf "\n${SEP}\n"
printf "  ${M}${B}◆ %s${R}  ${D}·${R} ${G}%s${R}  ${D}·${R} ${T}%s${R}\n" "SYSTEM DASHBOARD" "$NOW" "$(date '+%A, %d %b %Y')"
printf "${SEP}\n"

printf "\n  ${M}${B}SISTEM${R}                     ${M}${B}JARINGAN${R}\n"
line "Uptime"  "$(uptime -p | sed 's/up //' | head -c 14)" "IP Lokal"  "$IP_L"
line "Cuaca"   "${WEATHER:0:14}"      "IP Publik" "$IP_P"
line "Hijriah" "$(hijri 2>/dev/null | head -c 14)" "Gateway"   "$GATEWAY"
line "CPU"     "${CPU_MODEL:0:14}" "Hostname"  "$(hostname)"

printf "\n  ${M}${B}PERFORMA${R}                   ${M}${B}AKTIVITAS${R}\n"
line "RAM"     "$(free -m | awk 'NR==2 {printf "%.1f/%.1fG", $3/1024, $2/1024}')" "Commands"  "$CMD_N"
line "CPU °C"  "${CPU_TEMP:0:14}"       "AI Reply"  "$AI_N"
line "Load"    "${LOAD:0:14}"           "Sesi"      "$SESS"
line "Proses"  "$(ps aux 2>/dev/null | wc -l)" "Shell" "bash"

printf "\n  ${M}${B}BATERAI${R}                    ${M}${B}STATUS SISTEM${R}\n"
line "Level"   "${B_LVL}%"               "Kernel"    "$(uname -r | head -c 13)"
line "Suhu"    "${B_TMP}°C"              "Arch"      "$(uname -m)"
line "Status"  "${B_STS:0:14}"           "Terminal"  "$(echo $TERM | head -c 13)"
line "Health"  "${B_HLT:0:14}"           "Timezone"  "$(date +%Z)"
line "Voltage" "$B_VLT"                  "Locale"    "${LANG:0:13}"

printf "\n${SEP}\n\n"
