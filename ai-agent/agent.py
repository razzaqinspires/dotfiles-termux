#!/usr/bin/env python3
import os
import json
import subprocess
import datetime

# Lokasi file
AI_DIR = os.path.dirname(os.path.abspath(__file__))
CONFIG_FILE = os.path.join(AI_DIR, "config.json")
CACHE_FILE = os.path.join(AI_DIR, "cache.txt")

def load_config():
    if os.path.exists(CONFIG_FILE):
        with open(CONFIG_FILE, "r") as f:
            return json.load(f)
    return {"name": "User", "style": "Jarvis"}

def generate_greeting(name, style):
    hour = datetime.datetime.now().hour
    time_greet = "pagi" if hour < 12 else "siang" if hour < 18 else "malam"
    
    # Prompt untuk tgpt
    prompt = f"Berikan sapaan singkat (maksimal 12 kata) untuk {name} dengan gaya {style}. Waktu sekarang {time_greet}. Tanpa emoji."
    
    try:
        # Panggil tgpt dengan batas waktu 4 detik
        result = subprocess.run(["tgpt", prompt], capture_output=True, text=True, timeout=4)
        if result.returncode == 0 and len(result.stdout.strip()) > 5:
            return result.stdout.strip()
    except Exception:
        pass
        
    # Cadangan jika AI gagal/koneksi lambat
    return f"Selamat {time_greet}, {name}. Semua sistem berjalan normal."

config = load_config()
name = config.get("name", "User")
style = config.get("style", "Jarvis")

# Gunakan cache jika umurnya belum 1 jam (agar terminal instan)
use_cache = False
if os.path.exists(CACHE_FILE):
    mtime = os.path.getmtime(CACHE_FILE)
    if datetime.datetime.now().timestamp() - mtime < 3600:
        with open(CACHE_FILE, "r") as f:
            greeting = f.read().strip()
            use_cache = True

# Jika belum ada cache atau sudah kadaluarsa, minta AI buat yang baru
if not use_cache:
    greeting = generate_greeting(name, style)
    with open(CACHE_FILE, "w") as f:
        f.write(greeting)

# Cetak hasil (dengan warna biru/cyan agar keren)
print(f"\033[38;2;137;180;250m🤖 AI Assistant:\033[0m {greeting}")
