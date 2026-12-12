#!/data/data/com.termux/files/usr/bin/bash

# ── Warna Catppuccin Mocha (pakai $'\e' biar ESC tidak rusak) ──
M=$'\e[38;2;203;166;247m'   # mauve
G=$'\e[38;2;166;227;161m'   # green
Y=$'\e[38;2;249;226;175m'   # yellow
T=$'\e[38;2;205;214;244m'   # text
R=$'\e[0m'                  # reset

# ── Garis (pakai ASCII '-' biar anti-gagal rendering) ──
LINE=$(printf '%.0s-' $(seq 1 60))

# ── Header ──
printf "${M}%s${R}\n" "$LINE"
printf "${M}  Termux Dashboard${R} | ${T}%s${R}\n" "$(date '+%A, %d %B %Y')"
printf "${M}%s${R}\n" "$LINE"

# ── AI Greeting ──
python3 ~/dotfiles/ai-agent/agent.py

# ── Header ──
draw_line

# ── Cuaca ──
KOTA="Jakarta" # Ganti dengan kotamu
CUACA=$(curl -s "wttr.in/$KOTA?format=%C+%t" | sed 's/+/ /g')

# ── Waktu & Hijriah ──
JAM=$(date '+%H:%M')

# hijri-cli keluarkan format seperti: "21 Rajab 1447 AH"
# jangan diparse awk — ambil apa adanya, buang baris kosong
HIJRI=$(hijri 2>/dev/null | tr -s '\n' ' ' | sed -E 's/ [0-9]{2}:[0-9]{2}(:[0-9]{2})?//; s/ +$//')
[ -z "$HIJRI" ] && HIJRI="(hijri-cli belum aktif)"

printf "  ${G}󰥔 Waktu${R}   : ${T}%s${R}\n" "$JAM"
printf "  ${G}󰃭 Hijriah${R} : ${T}%s${R}\n" "$HIJRI"
printf "  ${G}󰖐 Cuaca${R}   : ${T}%s (%s)${R}\n" "$CUACA" "$KOTA"

printf "${M}%s${R}\n" "$LINE"

# ── Info Sistem (fastfetch pipe, tanpa warna bawaan) ──
fastfetch --structure Memory:CPU --logo none --pipe 2>/dev/null | while IFS= read -r l; do
  [ -z "$l" ] && continue
  printf "  ${Y}%s${R}\n" "$l"
done

printf "${M}%s${R}\n" "$LINE"
echo ""
