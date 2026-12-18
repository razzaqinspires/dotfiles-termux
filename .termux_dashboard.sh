#!/data/data/com.termux/files/usr/bin/bash

M=$'\e[38;2;203;166;247m'; G=$'\e[38;2;166;227;161m'
Y=$'\e[38;2;249;226;175m'; T=$'\e[38;2;205;214;244m'
D=$'\e[38;2;88;91;112m';   B=$'\e[1m'; R=$'\e[0m'
SEP="${D}$(printf '─%.0s' $(seq 1 62))${R}"

# 1. Header NEXUS (timeout 3 detik)
timeout 3 python3 ~/dotfiles/ai-agent/agent.py 2>/dev/null

NOW=$(date '+%H:%M')

# 2. Ambil cuaca & baterai di background, tunggu maks 2.5 detik
( timeout 2 curl -s "wttr.in/?format=%C+%t" > "$HOME/.cache/weather.txt" 2>/dev/null ) &
( timeout 2 termux-battery-status > "$HOME/.cache/battery.json" 2>/dev/null ) &
sleep 2.5

WEATHER=$(cat "$HOME/.cache/weather.txt" 2>/dev/null | sed 's/+/ /g' | head -c 20)
[ -z "$WEATHER" ] && WEATHER="N/A"

B_LVL="?"; B_TMP="?"; B_STS="?"
if [ -s "$HOME/.cache/battery.json" ]; then
  BAT=$(timeout 1 python3 -c "import json; d=json.load(open('$HOME/.cache/battery.json')); print(f\"{d.get('percentage',0)}|{d.get('temperature',0)}|{d.get('status','?')}\")" 2>/dev/null)
  if [ -n "$BAT" ]; then
    IFS='|' read -r B_LVL B_TMP B_STS <<< "$BAT"
  fi
fi

IP_L=$(ifconfig 2>/dev/null | grep -E 'inet ' | grep -v '127.0.0.1' | awk '{print $2}' | head -n1)
[ -z "$IP_L" ] && IP_L="N/A"

CPU_MODEL=$(getprop ro.soc.model 2>/dev/null)
[ -z "$CPU_MODEL" ] && CPU_MODEL="Android SoC"

HIJRI="N/A"
if command -v hijri >/dev/null 2>&1; then
    HJ=$(timeout 1 hijri 2>/dev/null | head -c 14)
    [ -n "$HJ" ] && HIJRI="$HJ"
fi

CMD_N=0; AI_N=0; SESS=0
[ -f "$HOME/.cache/nexus_stats.json" ] && CMD_N=$(timeout 1 python3 -c "import json; print(json.load(open('$HOME/.cache/nexus_stats.json')).get('commands',0))" 2>/dev/null)
[ -f "$HOME/.cache/nexus_stats.json" ] && AI_N=$(timeout 1 python3 -c "import json; print(json.load(open('$HOME/.cache/nexus_stats.json')).get('ai_replies',0))" 2>/dev/null)
[ -f "$HOME/dotfiles/ai-agent/state.json" ] && SESS=$(timeout 1 python3 -c "import json; print(json.load(open('$HOME/dotfiles/ai-agent/state.json')).get('sessions',0))" 2>/dev/null)
[ -z "$CMD_N" ] && CMD_N=0
[ -z "$AI_N" ] && AI_N=0
[ -z "$SESS" ] && SESS=0

line() {
  printf "  ${D}│${R} ${Y}%-9s${R} ${T}%-14s${R} ${D}│${R} ${Y}%-9s${R} ${T}%-13s${R}\n" "$1" "${2:-N/A}" "$3" "${4:-N/A}"
}

printf "\n${SEP}\n"
printf "  ${M}${B}◆ %s${R}  ${D}·${R} ${G}%s${R}  ${D}·${R} ${T}%s${R}\n" "SYSTEM DASHBOARD" "$NOW" "$(date '+%A, %d %b %Y')"
printf "${SEP}\n"

printf "\n  ${M}${B}SISTEM${R}                     ${M}${B}JARINGAN${R}\n"
line "Uptime"  "$(uptime -p 2>/dev/null | sed 's/up //' | head -c 14)" "IP Lokal"  "$IP_L"
line "Cuaca"   "${WEATHER:0:14}"      "CPU"       "${CPU_MODEL:0:13}"
line "Hijriah" "${HIJRI:0:14}"        "Hostname"  "$(hostname 2>/dev/null || echo 'N/A')"

printf "\n  ${M}${B}PERFORMA${R}                   ${M}${B}AKTIVITAS${R}\n"
RAM=$(free -m 2>/dev/null | awk 'NR==2 {printf "%.1f/%.1fG", $3/1024, $2/1024}')
[ -z "$RAM" ] && RAM="N/A"
line "RAM"     "$RAM"                    "Commands"  "$CMD_N"
line "Baterai" "${B_LVL}%"               "AI Reply"  "$AI_N"
line "Suhu"    "${B_TMP}°C"              "Sesi"      "$SESS"

printf "\n${SEP}\n\n"
