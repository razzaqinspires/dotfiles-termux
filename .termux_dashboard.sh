#!/data/data/com.termux/files/usr/bin/bash

M=$'\e[38;2;203;166;247m'
G=$'\e[38;2;166;227;161m'
Y=$'\e[38;2;249;226;175m'
T=$'\e[38;2;205;214;244m'
R=$'\e[0m'

LINE=$(printf '%.0s-' $(seq 1 60))

# 1. Garis Atas
printf "${M}%s${R}\n" "$LINE"

# 2. Panggil AI (Jika error, diamkan saja)
python3 ~/dotfiles/ai-agent/agent.py 2>/dev/null

# 3. Garis Tengah
printf "${M}%s${R}\n" "$LINE"

# 4. Waktu & Hijriah & Cuaca
JAM=$(date '+%H:%M')
HIJRI=$(hijri 2>/dev/null | tr -s '\n' ' ' | sed -E 's/ [0-9]{2}:[0-9]{2}(:[0-9]{2})?//; s/ +$//')
KOTA="Jakarta"
CUACA=$(curl -s "wttr.in/$KOTA?format=%C+%t" | sed 's/+/ /g')

printf "  ${G}󰥔 Waktu${R}   : ${T}%s${R}\n" "$JAM"
printf "  ${G}󰃭 Hijriah${R} : ${T}%s${R}\n" "$HIJRI"
printf "  ${G}󰖐 Cuaca${R}   : ${T}%s (%s)${R}\n" "$CUACA" "$KOTA"

printf "${M}%s${R}\n" "$LINE"

# 5. Info Sistem
fastfetch --structure Memory:CPU --logo none --pipe 2>/dev/null | while IFS= read -r l; do
  [ -z "$l" ] && continue
  printf "  ${Y}%s${R}\n" "$l"
done

printf "${M}%s${R}\n" "$LINE"
echo ""
