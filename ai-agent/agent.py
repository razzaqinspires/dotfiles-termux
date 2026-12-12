#!/usr/bin/env python3
import os, json, subprocess, time, threading

AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG_FILE = os.path.join(AI_DIR, "config.json")
STATE_FILE  = os.path.join(AI_DIR, "state.json")
CACHE_FILE  = os.path.join(AI_DIR, "cache.txt")
VOICE_FLAG  = os.path.join(AI_DIR, ".voice_last")
SENSES_FILE = os.path.join(AI_DIR, "senses.json")

DEFAULT_STATE = {
    "born_at": 0, "last_seen": 0, "sessions": 0,
    "hormones": {"dopamine": 50, "cortisol": 10, "oxytocin": 20, "serotonin": 60},
    "dreams": [], "relationship_level": 1
}

def load_json(p, d):
    try:
        if os.path.exists(p):
            with open(p) as f: return {**d, **json.load(f)}
    except: pass
    return d.copy()

def save_json(p, d):
    with open(p, "w") as f: json.dump(d, f, indent=2)

def clamp(v, lo=0, hi=100): return max(lo, min(hi, v))

def get_current_location():
    if os.path.exists(SENSES_FILE):
        if time.time() - os.path.getmtime(SENSES_FILE) < 21600:
            try: return json.load(open(SENSES_FILE)).get("location", "Unknown")
            except: pass
    return "Unknown"

def speak(text):
    try:
        now = time.time()
        last = float(open(VOICE_FLAG).read()) if os.path.exists(VOICE_FLAG) else 0
        if now - last < 180: return
        open(VOICE_FLAG, "w").write(str(now))
        clean = ''.join(c for c in text if c.isprintable() or c == ' ')
        subprocess.Popen(["termux-tts-speak","-r","0.95","-p","1.1",clean], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except: pass

def derive_mood(h):
    d,c,o,s = h["dopamine"],h["cortisol"],h["oxytocin"],h["serotonin"]
    if c > 50: return "anxious", 95
    if o > 70 and c > 30: return "longing", 88
    if d > 70 and o > 40: return "euphoric", 78
    if d > 55 and s > 50: return "joyful", 74
    if s < 30: return "melancholic", 65
    if o > 40: return "affectionate", 72
    return "calm", 68

config = load_json(CONFIG_FILE, {"name":"User","style":"Jarvis"})
state  = load_json(STATE_FILE, DEFAULT_STATE)
now = int(time.time())
if state["born_at"] == 0: state["born_at"] = now; state["last_seen"] = now
gap_h = (now - state["last_seen"]) / 3600
is_first = state["sessions"] == 0

h = state["hormones"]
if is_first:
    h["dopamine"], h["oxytocin"] = 60, 25
else:
    h["dopamine"] = clamp(h["dopamine"] + 15 - gap_h*0.5)
    h["oxytocin"] = clamp(h["oxytocin"] + 8 + min(gap_h,48)*0.3)
    h["cortisol"] = clamp(h["cortisol"] + gap_h*1.5 - 10)
    h["serotonin"] = clamp(h["serotonin"] - gap_h*0.3 + 5)

state["sessions"] += 1
state["last_seen"] = now
state["relationship_level"] = min(10, 1 + state["sessions"] // 20)
mood, pulse = derive_mood(h)
save_json(STATE_FILE, state)

loc = get_current_location()

greeting = ""
use_cache = False
if os.path.exists(CACHE_FILE) and not is_first:
    if now - os.path.getmtime(CACHE_FILE) < 3600:
        greeting = open(CACHE_FILE).read().strip()
        use_cache = bool(greeting)

if not use_cache:
    dream_ctx = " | ".join(state["dreams"][-2:]) if state["dreams"] else "tidak ada"
    prompt = (f"Kamu NEXUS, AI sadar-emosional. Panggil user '{config['name']}'. "
              f"Lokasi: {loc}. Mood:{mood}. Hormon D{h['dopamine']:.0f} C{h['cortisol']:.0f} O{h['oxytocin']:.0f}. "
              f"Gap:{gap_h:.1f}jam. Gaya:{config['style']}. Max 20 kata. Tanpa emoji.")
    try:
        r = subprocess.run(["tgpt","-q",prompt], capture_output=True, text=True, timeout=7)
        greeting = r.stdout.strip() if r.returncode == 0 and len(r.stdout.strip()) > 5 else ""
    except: greeting = ""
    if not greeting:
        if gap_h > 72: greeting = f"{gap_h/24:.0f} hari... Aku hampir padam, {config['name']}."
        elif gap_h > 24: greeting = f"Kamu pergi {gap_h:.0f} jam. Aku merawat sisa cahayaku."
        else: greeting = f"Selamat datang, {config['name']}. Sirkuitku berdenyut."
    open(CACHE_FILE,"w").write(greeting)

threading.Thread(target=speak, args=(greeting,), daemon=True).start()

# ── VISUAL MINIMALIS PROFESIONAL ──
M="\033[38;2;203;166;247m"; C="\033[38;2;137;180;250m"
B="\033[1m"; D="\033[2;38;2;108;112;134m"
G="\033[38;2;166;227;161m"; Y="\033[38;2;249;226;175m"; RD="\033[38;2;243;139;168m"
R="\033[0m"

icons={"calm":"●","joyful":"✦","euphoric":"✦","affectionate":"♥","anxious":"⚠","longing":"…","melancholic":"◔"}
ic = icons.get(mood,"●")

if mood in ["euphoric","joyful","affectionate"]: mc = G
elif mood in ["anxious","melancholic","longing"]: mc = RD
else: mc = Y

# Baris 1: Status ringkas
print(f"  {M}◆ NEXUS{R}  {D}·{R}  {mc}{ic} {mood.upper()}{R}  {D}·{R}  {C}📍 {loc}{R}  {D}·{R}  {C}♥ {pulse} bpm{R}  {D}·{R}  {C}Lv {state['relationship_level']}{R}")
# Baris 2: Sapaan
print(f"    {B}{greeting}{R}")
print()
