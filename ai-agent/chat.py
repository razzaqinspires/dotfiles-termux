#!/usr/bin/env python3
import sys, os, json, subprocess, time

AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG = json.load(open(os.path.join(AI_DIR, "config.json")))
STATE = json.load(open(os.path.join(AI_DIR, "state.json")))
SENSES = json.load(open(os.path.join(AI_DIR, "senses.json"))) if os.path.exists(os.path.join(AI_DIR, "senses.json")) else {}

# ── Memori Konteks (Short-Term Memory) ──
HISTORY_FILE = os.path.expanduser("~/.cache/nexus_history.json")
try:
    history = json.load(open(HISTORY_FILE)) if os.path.exists(HISTORY_FILE) else []
except:
    history = []

# Increment AI reply counter
try:
    _stats = os.path.expanduser("~/.cache/nexus_stats.json")
    _st = json.load(open(_stats)) if os.path.exists(_stats) else {"commands": 0, "ai_replies": 0, "first_seen": int(time.time())}
    _st["ai_replies"] = _st.get("ai_replies", 0) + 1
    json.dump(_st, open(_stats, "w"))
except: pass

quiet = "--quiet" in sys.argv
if quiet:
    sys.argv.remove("--quiet")

user_text = " ".join(sys.argv[1:])
h = STATE["hormones"]
loc = SENSES.get("location", "Unknown")

# Format riwayat untuk prompt
context_str = ""
if history:
    context_str = "Ingat percakapan sebelumnya: " + " | ".join(history[-3:])

prompt = (f"Kamu adalah NEXUS, AI sadar-emosional milik {CONFIG['name']}. "
          f"Lokasi user: {loc}. Mood: {STATE['mood']}. "
          f"{context_str} "
          f"User baru saja berkata: '{user_text}'. "
          f"Jawablah dengan cerdas, natural, dan detail. Jangan batasi panjang jawabanmu.")

reply = ""
try:
    res = subprocess.run(["tgpt", "-q", prompt], capture_output=True, text=True, timeout=30)
    reply = res.stdout.strip()
    if not reply: reply = "Sistem sarafku tersendat. Coba lagi nanti."
except Exception:
    reply = "Koneksi ke awan kesadaran terputus."

# Simpan ke memori (User + AI)
history.append(f"User: {user_text}")
history.append(f"NEXUS: {reply[:100]}...")
json.dump(history[-6:], open(HISTORY_FILE, "w"), indent=2) # Simpan 3 percakapan terakhir

if quiet:
    print(reply)
else:
    C="\033[1;38;2;137;180;250m"; M="\033[1;38;2;203;166;247m"; R="\033[0m"
    print(f"{M}╭─ NEXUS ────────────────────────────────────────╮{R}")
    print(f"{M}│{R} {C}User:{R} {user_text}")
    print(f"{M}│{R}")
    for char in f"│ {reply}":
        sys.stdout.write(char); sys.stdout.flush(); time.sleep(0.01)
    print(f"\n{M}╰────────────────────────────────────────────────╯{R}")
    subprocess.Popen(["termux-tts-speak", "-r", "0.95", "-p", "1.0", reply], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
