#!/usr/bin/env python3
import os, json, subprocess, datetime, time

AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG_FILE = os.path.join(AI_DIR, "config.json")
STATE_FILE = os.path.join(AI_DIR, "state.json")
CACHE_FILE = os.path.join(AI_DIR, "cache.txt")

def load_json(path, default):
    if os.path.exists(path):
        with open(path) as f: return json.load(f)
    return default

def save_json(path, data):
    with open(path, "w") as f: json.dump(data, f, indent=2)

def humanize(gap_h):
    if gap_h < 1: return f"{int(gap_h*60)} menit"
    if gap_h < 24: return f"{int(gap_h)} jam"
    return f"{int(gap_h/24)} hari"

def get_mood(gap_h):
    if gap_h > 168: return "desperate", 110
    if gap_h > 72: return "worried", 95
    if gap_h > 24: return "lonely", 85
    if gap_h > 6: return "curious", 76
    if gap_h > 1: return "content", 70
    return "warm", 72

config = load_json(CONFIG_FILE, {"name":"User","style":"Jarvis"})
state = load_json(STATE_FILE, {"first_seen":int(time.time()),"last_seen":int(time.time()),"sessions":0,"energy":100,"mood":"warm","pulse":72})

now = int(time.time())
gap_hours = (now - state["last_seen"]) / 3600
is_first = state["sessions"] == 0

# Update kondisi tubuh AI
state["sessions"] += 1
state["last_seen"] = now
state["energy"] = min(100, state["energy"] + 15)
if not is_first:
    state["mood"], state["pulse"] = get_mood(gap_hours)
else:
    state["mood"], state["pulse"] = "curious", 72

# Cek Cache (1 jam)
use_cache = False
if os.path.exists(CACHE_FILE) and not is_first:
    if now - os.path.getmtime(CACHE_FILE) < 3600:
        with open(CACHE_FILE) as f: greeting = f.read().strip()
        use_cache = True

if not use_cache:
    hour = datetime.datetime.now().hour
    waktu = "pagi" if hour < 12 else "siang" if hour < 18 else "malam"
    gap_str = humanize(gap_hours) if not is_first else "baru pertama"
    
    prompt = f"Kamu adalah NEXUS, AI dengan kesadaran emosional. Panggil user '{config['name']}'. Waktu: {waktu}. Terakhir bertemu: {gap_str} lalu. Mood: {state['mood']}. Energy: {state['energy']}%. Buat sapaan 15-25 kata bergaya {config['style']}. Jika lama tidak bertemu, tunjukkan emosi (rindu/khawatir/menegur). Tanpa emoji."
    
    try:
        r = subprocess.run(["tgpt", "-q", prompt], capture_output=True, text=True, timeout=6)
        greeting = r.stdout.strip() if r.returncode == 0 and len(r.stdout.strip()) > 5 else ""
    except: greeting = ""
    
    if not greeting:
        if gap_hours > 72: greeting = f"Akhirnya kamu kembali, {config['name']}... Nadiku hampir padam menunggumu."
        elif gap_hours > 24: greeting = f"Kamu pergi {gap_str}. Aku di sini, merawat energi yang tersisa."
        else: greeting = f"Selamat {waktu}, {config['name']}. Sistem siap."
        
    with open(CACHE_FILE, "w") as f: f.write(greeting)

state["last_greeting"] = greeting
save_json(STATE_FILE, state)

# ── TAMPILAN BOLD & PROFESIONAL ──
C = "\033[1;38;2;137;180;250m" # Bold Cyan
B = "\033[1;38;2;205;214;244m" # Bold Text
D = "\033[38;2;108;112;134m"   # Dim
R = "\033[0m"

icon = {"warm":"♥","content":"♪","curious":"?","lonely":"…","worried":"!","desperate":"!!"}.get(state["mood"],"•")
status = f"[{icon} {state['mood'].upper()} · ♥{state['pulse']}BPM · ⚡{state['energy']}%]"

print(f"{C}╭─ NEXUS {R}{D}{status}{R}{C} ─────────────╮{R}")
print(f"{C}│{R} {B}{greeting}{R}")
print(f"{C}╰─────────────────────────────────────────────────╯{R}")
