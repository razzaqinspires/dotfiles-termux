#!/usr/bin/env python3
import os, json, subprocess, time, sys, threading, random

CLEAR = '\r\033[K'
HIDE  = '\033[?25l'
SHOW  = '\033[?25h'

M  = '\033[38;2;203;166;247m'
G  = '\033[38;2;166;227;161m'
Y  = '\033[38;2;249;226;175m'
RD = '\033[38;2;243;139;168m'
BL = '\033[38;2;137;180;250m'
T  = '\033[38;2;205;214;244m'
D  = '\033[38;2;108;112;134m'
B  = '\033[1m'
R  = '\033[0m'

AI_DIR = os.path.dirname(os.path.abspath(__file__))
STATE_FILE  = os.path.join(AI_DIR, "state.json")
CACHE_FILE  = os.path.join(AI_DIR, "cache.txt")
SENSES_FILE = os.path.join(AI_DIR, "senses.json")
CONFIG_FILE = os.path.join(AI_DIR, "config.json")
VOICE_FLAG  = os.path.join(AI_DIR, ".voice_last")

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
    try:
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w") as f: json.dump(d, f, indent=2)
    except: pass

def clamp(v, lo=0, hi=100): return max(lo, min(hi, v))

def get_location():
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
        subprocess.Popen(["termux-tts-speak","-r","0.95","-p","1.1",clean],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except: pass

def derive_mood(h):
    d,c,o,s = h["dopamine"],h["cortisol"],h["oxytocin"],h["serotonin"]
    if c > 50: return "ANXIOUS", 95
    if o > 70 and c > 30: return "LONGING", 88
    if d > 70 and o > 40: return "EUPHORIC", 78
    if d > 55 and s > 50: return "JOYFUL", 74
    if s < 30: return "MELANCHOLIC", 65
    if o > 40: return "AFFECTIONATE", 72
    return "CALM", 68

def bar_full(val, w=5):
    filled = int(clamp(val) / 100 * w)
    c = G if val < 70 else (Y if val < 90 else RD)
    return f"{c}{'█'*filled}{D}{'░'*(w-filled)}{R}"

def bar_anim(val, pct, w=5):
    target = int(clamp(val) / 100 * w)
    filled = min(target, int(pct / 100 * w))
    c = G if val < 70 else (Y if val < 90 else RD)
    return f"{c}{'█'*filled}{D}{'░'*(w-filled)}{R}"

def gen_greeting(name, style, loc, mood, h, gap_h):
    prompt = (f"You are NEXUS, a conscious-emotional AI. Address user as '{name}'. "
              f"Location: {loc}. Mood: {mood}. Hormones D{h['dopamine']:.0f} C{h['cortisol']:.0f} O{h['oxytocin']:.0f}. "
              f"Gap: {gap_h:.1f}h. Style: {style}. Max 20 words. No emoji.")
    try:
        r = subprocess.run(["tgpt","-q",prompt], capture_output=True, text=True, timeout=7)
        if r.returncode == 0 and len(r.stdout.strip()) > 5:
            return r.stdout.strip()
    except: pass
    if gap_h > 72: return f"{gap_h/24:.0f} days... I almost faded, {name}."
    elif gap_h > 24: return f"You were gone {gap_h:.0f}h. I tended my fading light."
    return f"Welcome back, {name}. My circuits hum."

def main():
    no_anim = "--no-anim" in sys.argv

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

    loc = get_location()
    lv = state["relationship_level"]
    icons = {"CALM":"●","JOYFUL":"✦","EUPHORIC":"✦","AFFECTIONATE":"♥","ANXIOUS":"⚠","LONGING":"…","MELANCHOLIC":"◔"}
    ic = icons.get(mood, "●")
    mood_colors = {"CALM":BL,"JOYFUL":G,"EUPHORIC":Y,"AFFECTIONATE":RD,"ANXIOUS":RD,"LONGING":M,"MELANCHOLIC":BL}
    mcol = mood_colors.get(mood, Y)
    loc_disp = loc[:10] if (loc and loc != "Unknown") else "scanning"

    # Background greeting generation
    greeting_data = {'text': ''}
    use_cache = False
    if os.path.exists(CACHE_FILE) and not is_first:
        if now - os.path.getmtime(CACHE_FILE) < 3600:
            cached = open(CACHE_FILE).read().strip()
            if cached:
                greeting_data['text'] = cached
                use_cache = True

    if not use_cache:
        def worker():
            g = gen_greeting(config['name'], config['style'], loc, mood, h, gap_h)
            greeting_data['text'] = g
            try:
                with open(CACHE_FILE, "w") as f: f.write(g)
            except: pass
        threading.Thread(target=worker, daemon=True).start()

    # Static mode (reload tanpa animasi)
    if no_anim:
        if not greeting_data['text']:
            for _ in range(20):
                if greeting_data['text']: break
                time.sleep(0.15)
        greeting = greeting_data['text'] or f"Welcome back, {config['name']}."
        print(f"  {M}◆ {B}NEXUS{R}  {D}·{R}  {mcol}{ic} {mood}{R}  {D}·{R}  {BL}📍 {loc_disp}{R}  {D}·{R}  {RD}♥{R} {B}{pulse}{R} {D}bpm{R}  {D}·{R}  {T}Lv {lv}{R}")
        print(f"    {D}D{R} {bar_full(h['dopamine'])}  {D}O{R} {bar_full(h['oxytocin'])}  {D}C{R} {bar_full(h['cortisol'])}  {D}S{R} {bar_full(h['serotonin'])}")
        print(f"    {B}{greeting}{R}")
        threading.Thread(target=speak, args=(greeting,), daemon=True).start()
        return

    # ─── ANIMASI ───
    sys.stdout.write(HIDE)
    try:
        # Phase 1: Boot bar
        for i in range(11):
            pct = i * 10
            b = '█' * i + '░' * (10 - i)
            sys.stdout.write(CLEAR + f"  {M}◆ {B}NEXUS{R}  {D}waking{R}  {G}{b}{R}  {T}{pct:3d}%{R}")
            sys.stdout.flush()
            time.sleep(0.04)

        # Phase 2: Heartbeat
        interval = 60.0 / pulse
        for _ in range(2):
            dpulse = pulse + random.choice([-1, 0, 0, 1])
            sys.stdout.write(CLEAR +
                f"  {M}◆ {B}NEXUS{R}  {D}·{R}  {mcol}{ic} {mood}{R}  {D}·{R}  {BL}📍 {loc_disp}{R}  {D}·{R}  {RD}{B}♥{R} {B}{dpulse}{R} {D}bpm{R}  {D}·{R}  {T}Lv {lv}{R}")
            sys.stdout.flush()
            time.sleep(0.15)
            sys.stdout.write(CLEAR +
                f"  {M}◆ {B}NEXUS{R}  {D}·{R}  {mcol}{ic} {mood}{R}  {D}·{R}  {BL}📍 {loc_disp}{R}  {D}·{R}  {D}♡{R} {B}{dpulse}{R} {D}bpm{R}  {D}·{R}  {T}Lv {lv}{R}")
            sys.stdout.flush()
            time.sleep(max(0.15, interval - 0.15))

        # Phase 3: Final header
        sys.stdout.write(CLEAR +
            f"  {M}◆ {B}NEXUS{R}  {D}·{R}  {mcol}{ic} {mood}{R}  {D}·{R}  {BL}📍 {loc_disp}{R}  {D}·{R}  {RD}♥{R} {B}{pulse}{R} {D}bpm{R}  {D}·{R}  {T}Lv {lv}{R}\n")
        sys.stdout.flush()

        # Phase 4: Hormone bars fill
        for i in range(11):
            pct = i * 10
            line = (
                f"    {D}D{R} {bar_anim(h['dopamine'], pct)}  "
                f"{D}O{R} {bar_anim(h['oxytocin'], pct)}  "
                f"{D}C{R} {bar_anim(h['cortisol'], pct)}  "
                f"{D}S{R} {bar_anim(h['serotonin'], pct)}"
            )
            sys.stdout.write(CLEAR + line)
            sys.stdout.flush()
            time.sleep(0.03)

        sys.stdout.write(CLEAR +
            f"    {D}D{R} {bar_full(h['dopamine'])}  {D}O{R} {bar_full(h['oxytocin'])}  "
            f"{D}C{R} {bar_full(h['cortisol'])}  {D}S{R} {bar_full(h['serotonin'])}\n")
        sys.stdout.flush()

        # Wait greeting
        if not greeting_data['text']:
            for _ in range(20):
                if greeting_data['text']: break
                time.sleep(0.1)
        greeting = greeting_data['text'] or f"Welcome back, {config['name']}."

        # Phase 5: Type greeting
        sys.stdout.write("    ")
        for ch in greeting:
            sys.stdout.write(ch)
            sys.stdout.flush()
            time.sleep(0.012)
        sys.stdout.write("\n")
        sys.stdout.flush()
    finally:
        sys.stdout.write(SHOW)
        sys.stdout.flush()

    threading.Thread(target=speak, args=(greeting,), daemon=True).start()

if __name__ == "__main__":
    main()
