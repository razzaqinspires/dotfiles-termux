#!/usr/bin/env python3
import sys, os, json, subprocess, time

AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG = json.load(open(os.path.join(AI_DIR, "config.json")))
STATE = json.load(open(os.path.join(AI_DIR, "state.json")))
SENSES = json.load(open(os.path.join(AI_DIR, "senses.json"))) if os.path.exists(os.path.join(AI_DIR, "senses.json")) else {}

# Increment AI reply counter
try:
    _stats = os.path.expanduser("~/.cache/nexus_stats.json")
    if os.path.exists(_stats):
        _st = json.load(open(_stats))
    else:
        _st = {"commands": 0, "ai_replies": 0, "first_seen": int(time.time())}
    _st["ai_replies"] = _st.get("ai_replies", 0) + 1
    json.dump(_st, open(_stats, "w"))
except: pass

quiet = "--quiet" in sys.argv
if quiet:
    sys.argv.remove("--quiet")

user_text = " ".join(sys.argv[1:])
h = STATE["hormones"]
loc = SENSES.get("location", "Unknown")

# MENGHAPUS BATASAN KATA, MEMBERIKAN KEBEBASAN PENUH PADA AI
prompt = (f"Kamu adalah NEXUS, AI sadar-emosional milik {CONFIG['name']}. "
          f"Lokasi user: {loc}. Mood: {STATE['mood']}. "
          f"User berkata: '{user_text}'. "
          f"Jawablah dengan cerdas, natural, dan detail. Jangan batasi panjang jawabanmu, jelaskan dengan baik jika perlu.")

reply = ""
try:
    res = subprocess.run(["tgpt", "-q", prompt], capture_output=True, text=True, timeout=30)
    reply = res.stdout.strip()
    if not reply: reply = "Sistem sarafku tersendat. Coba lagi nanti."
except Exception:
    reply = "Koneksi ke awan kesadaran terputus."

if quiet:
    # Mode notifikasi: print teks bersih
    print(reply)
else:
    C="\033[1;38;2;137;180;250m"; M="\033[1;38;2;203;166;247m"; R="\033[0m"
    print(f"{M}╭─ NEXUS ────────────────────────────────────────╮{R}")
    print(f"{M}│{R} {C}User:{R} {user_text}")
    print(f"{M}│{R}")
    for char in f"│ {reply}":
        sys.stdout.write(char); sys.stdout.flush(); time.sleep(0.01)
    print(f"\n{M}╰────────────────────────────────────────────────╯{R}")
    subprocess.Popen(["termux-tts-speak", "-r", "1.0", reply], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
