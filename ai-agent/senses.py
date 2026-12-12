#!/usr/bin/env python3
import os, json, subprocess, time, urllib.request, shutil

AI_DIR = os.path.dirname(os.path.abspath(__file__))
SENSES_FILE = os.path.join(AI_DIR, "senses.json")

def get_gps():
    if not shutil.which("termux-location"): return None
    try:
        res = subprocess.run(["termux-location", "-p", "passive"], capture_output=True, text=True, timeout=5)
        if res.returncode == 0:
            d = json.loads(res.stdout)
            lat, lon = d.get("latitude"), d.get("longitude")
            if lat is not None and lon is not None:
                return (lat, lon)
    except: pass
    return None

def get_details(lat=None, lon=None):
    try:
        if lat is not None and lon is not None:
            url = f"https://nominatim.openstreetmap.org/reverse?format=json&lat={lat}&lon={lon}"
            req = urllib.request.Request(url, headers={'User-Agent': 'Nexus-Agent'})
            with urllib.request.urlopen(req, timeout=5) as resp:
                data = json.loads(resp.read().decode())
                addr = data.get("address", {})
                city = addr.get("city") or addr.get("town") or addr.get("suburb") or "Unknown"
                full = data.get("display_name", city)
                return city, full
        else:
            url = "http://ip-api.com/json"
            req = urllib.request.Request(url, headers={'User-Agent': 'Nexus-Agent'})
            with urllib.request.urlopen(req, timeout=5) as resp:
                data = json.loads(resp.read().decode())
                if data.get("status") == "success":
                    city = data.get("city") or data.get("regionName") or "Unknown"
                    full = f"{city}, {data.get('regionName')}, {data.get('country')}"
                    return city, full
    except: pass
    return "Unknown", "Alamat tidak diketahui"

# ── EKSEKUSI AMAN ──
coords = get_gps()
lat, lon = coords if coords else (None, None)
city, full_addr = get_details(lat, lon)

if city != "Unknown":
    old_data = {}
    if os.path.exists(SENSES_FILE):
        try: old_data = json.load(open(SENSES_FILE))
        except: pass
        
    old_city = old_data.get("location", city)
    is_moving = old_city != city
    
    data = {
        "location": city, 
        "full_address": full_addr,
        "is_moving": is_moving,
        "previous_city": old_city if is_moving else "",
        "updated": int(time.time())
    }
    json.dump(data, open(SENSES_FILE, "w"), indent=2)
    print(f"[Senses] Lokasi: {city} (Bergerak: {is_moving})")
else:
    print("[Senses] Gagal mendeteksi lokasi.")
