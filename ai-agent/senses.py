#!/usr/bin/env python3
import os, json, subprocess, time, urllib.request, shutil

AI_DIR = os.path.dirname(os.path.abspath(__file__))
SENSES_FILE = os.path.join(AI_DIR, "senses.json")

def is_termux():
    return shutil.which("termux-location") is not None

def get_gps_location():
    """Coba ambil lokasi dari GPS/Network Termux dengan timeout 5 detik."""
    if not is_termux(): return None
    try:
        # Gunakan provider 'passive' (lokasi terakhir) atau 'network' agar tidak hang
        result = subprocess.run(
            ["termux-location", "-p", "passive"],
            capture_output=True, text=True, timeout=5
        )
        if result.returncode != 0: return None
        data = json.loads(result.stdout)
        lat, lon = data.get("latitude"), data.get("longitude")
        if not lat or not lon: return None
        return lat, lon
    except Exception:
        return None

def reverse_geocode(lat, lon):
    """Ubah koordinat jadi nama kota via OpenStreetMap."""
    try:
        url = f"https://nominatim.openstreetmap.org/reverse?format=json&lat={lat}&lon={lon}"
        req = urllib.request.Request(url, headers={'User-Agent': 'Nexus-Termux-Agent'})
        with urllib.request.urlopen(req, timeout=5) as resp:
            geo = json.loads(resp.read().decode())
            addr = geo.get("address", {})
            return addr.get("city") or addr.get("town") or addr.get("suburb") or addr.get("county") or "Unknown"
    except Exception:
        return None

def get_ip_location():
    """Fallback: deteksi lokasi berdasarkan IP publik."""
    try:
        req = urllib.request.Request("http://ip-api.com/json", headers={'User-Agent': 'Nexus-Termux-Agent'})
        with urllib.request.urlopen(req, timeout=5) as resp:
            data = json.loads(resp.read().decode())
            if data.get("status") == "success":
                return data.get("city") or data.get("regionName") or "Unknown"
    except Exception:
        pass
    return None

# ── LOGIKA UTAMA ──
loc = None
source = "none"

# 1. Coba GPS (hanya jika di Termux)
coords = get_gps_location()
if coords:
    loc = reverse_geocode(coords[0], coords[1])
    if loc: source = "gps"

# 2. Fallback ke IP jika GPS gagal atau bukan Termux
if not loc:
    loc = get_ip_location()
    if loc: source = "ip"

# 3. Simpan hasil
if loc:
    data = {"location": loc, "source": source, "updated": int(time.time())}
    json.dump(data, open(SENSES_FILE, "w"), indent=2)
    # print(f"[Senses] Lokasi terdeteksi: {loc} (via {source})") # Opsional
