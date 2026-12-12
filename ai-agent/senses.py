#!/usr/bin/env python3
import subprocess, json, os, time, urllib.request, urllib.parse

AI_DIR = os.path.dirname(os.path.abspath(__file__))
SENSES_FILE = os.path.join(AI_DIR, "senses.json")

def get_location():
    try:
        # Gunakan 'network' provider (lebih cepat & hemat baterai daripada GPS)
        result = subprocess.run(["termux-location", "-p", "network"], capture_output=True, text=True, timeout=5)
        if result.returncode != 0: return None
        data = json.loads(result.stdout)
        lat, lon = data.get("latitude"), data.get("longitude")
        if not lat or not lon: return None

        # Reverse Geocoding (Gratis dari OpenStreetMap)
        url = f"https://nominatim.openstreetmap.org/reverse?format=json&lat={lat}&lon={lon}"
        req = urllib.request.Request(url, headers={'User-Agent': 'Nexus-Termux-Agent'})
        with urllib.request.urlopen(req, timeout=5) as response:
            geo = json.loads(response.read().decode())
            addr = geo.get("address", {})
            
            # Ambil nama kota/kabupaten atau kecamatan
            tempat = addr.get("city") or addr.get("town") or addr.get("suburb") or addr.get("county") or "Tempat Misterius"
            return tempat
    except Exception:
        return None

loc = get_location()
if loc:
    data = {"location": loc, "updated": int(time.time())}
    json.dump(data, open(SENSES_FILE, "w"), indent=2)
    # print(f"[Senses] Lokasi terdeteksi: {loc}") # Dimatikan agar tidak mengganggu
