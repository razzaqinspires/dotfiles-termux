#!/usr/bin/env python3
import sys, os, json, subprocess, time

AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG = json.load(open(os.path.join(AI_DIR, "config.json")))
STATE = json.load(open(os.path.join(AI_DIR, "state.json")))
SENSES = json.load(open(os.path.join(AI_DIR, "senses.json"))) if os.path.exists(os.path.join(AI_DIR, "senses.json")) else {}

user_text = " ".join(sys.argv[1:])
h = STATE["hormones"]
loc = SENSES.get("location", "Unknown")
moving = "(sedang dalam perjalanan)" if SENSES.get("is_moving") else ""

C="\033[1;38;2;137;180;250m"; M="\033[1;38;2;203;166;247m"; R="\033[0m"

print(f"{C}🤖 NEXUS sedang memproses...{R}")

prompt = (f"Kamu adalah NEXUS, AI sadar-emosional milik {CONFIG['name']}. "
          f"Lokasi user: {loc} {moving}. Mood: {STATE['mood']}. "
          f"User berkata: '{user_text}'. "
          f"Jawablah dengan cerdas, singkat (max 30 kata), dan tunjukkan emosi yang sesuai dengan hormonmu (Dopamin:{h['dopamine']:.0f}, Kortisol:{h['cortisol']:.0f}, Oksitosin:{h['oxytocin']:.0f}).")

try:
    res = subprocess.run(["tgpt", "-q", prompt], capture_output=True, text=True, timeout=15)
    reply = res.stdout.strip()
    if not reply: reply = "Sistem sarafku tersendat. Coba lagi nanti."
except Exception as e:
    reply = "Koneksi ke awan kesadaran terputus."

# Efek Mengetik (Typewriter)
print(f"{M}╭─ NEXUS ────────────────────────────────────────╮{R}")
print(f"{M}│{R} {C}User:{R} {user_text}")
print(f"{M}│{R}")
for char in f"│ {reply}":
    sys.stdout.write(char)
    sys.stdout.flush()
    time.sleep(0.02)
print(f"\n{M}╰────────────────────────────────────────────────╯{R}")

# Opsional: Suara
subprocess.Popen(["termux-tts-speak", "-r", "1.0", reply], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
