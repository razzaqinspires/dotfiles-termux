#!/usr/bin/env python3
"""NEXUS Dashboard — clean, mobile-safe, professional."""
import subprocess, json, os
from datetime import datetime

# Catppuccin Mocha
M='\033[38;2;203;166;247m'  # mauve
G='\033[38;2;166;227;161m'  # green
Y='\033[38;2;249;226;175m'  # yellow
RD='\033[38;2;243;139;168m' # red
BL='\033[38;2;137;180;250m' # blue
T='\033[38;2;205;214;244m'  # text
D='\033[38;2;108;112;134m'  # dim
B='\033[1m'
R='\033[0m'

def sh(cmd, t=2):
    try:
        return subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=t).stdout.strip()
    except:
        return ""

def pbar(pct, w=10):
    if pct is None: return f"{D}{'░'*w}{R}"
    filled = int(max(0, min(100, pct)) / 100 * w)
    c = G if pct < 50 else (Y if pct < 80 else RD)
    return f"{c}{'█'*filled}{D}{'░'*(w-filled)}{R}"

# 1. NEXUS header (dari agent.py)
os.system("timeout 5 python3 ~/dotfiles/ai-agent/agent.py 2>/dev/null")

# 2. Kumpulkan data (semua dengan timeout)
weather = sh("curl -s 'wttr.in/?format=%C+%t'", 2).replace('+', ' ')[:18] or "—"

bat_pct = bat_temp = None
try:
    b = json.loads(sh("termux-battery-status", 2))
    bat_pct = b.get('percentage')
    bat_temp = b.get('temperature')
except: pass

ram_pct = ram_s = None
try:
    p = sh("free -m | awk 'NR==2 {print $3, $2}'").split()
    u, t = int(p[0]), int(p[1])
    ram_pct = int(u/t*100)
    ram_s = f"{u/1024:.1f}/{t/1024:.1f}G"
except: pass

ip = sh("ifconfig 2>/dev/null | grep 'inet ' | grep -v 127.0.0.1 | awk '{print $2}' | head -1") or "—"
cpu = sh("getprop ro.soc.model 2>/dev/null")[:12] or "—"
host = sh("hostname")[:14] or "localhost"
up = sh("uptime -p 2>/dev/null | sed 's/up //'")[:16] or "—"

try:
    s = json.load(open(os.path.expanduser("~/.cache/nexus_stats.json")))
    cmd_n, ai_n = s.get('commands', 0), s.get('ai_replies', 0)
except: cmd_n, ai_n = 0, 0

try:
    sess = json.load(open(os.path.expanduser("~/dotfiles/ai-agent/state.json"))).get('sessions', 0)
except: sess = 0

# 3. Render
now = datetime.now().strftime("%H:%M")
date = datetime.now().strftime("%a, %d %b %Y")
W = 60
LINE = "━" * W

print()
print(f"{D}{LINE}{R}")
print(f"  {M}{B}◆ DASHBOARD{R}  {D}·{R} {T}{date}{R}  {D}·{R} {T}{now}{R}")
print(f"{D}{LINE}{R}")

print()
print(f"  {M}{B}◆ SYSTEM{R}")
print(f"  {D}│{R} {Y}{'Uptime':<10}{R} {T}{up}{R}")
print(f"  {D}│{R} {Y}{'CPU':<10}{R} {T}{cpu}{R}")
print(f"  {D}│{R} {Y}{'Weather':<10}{R} {T}{weather}{R}")
print(f"  {D}│{R} {Y}{'Host':<10}{R} {T}{host}{R}")

print()
print(f"  {M}{B}◆ RESOURCES{R}")
print(f"  {D}│{R} {Y}{'RAM':<10}{R} {pbar(ram_pct)} {T}{ram_s or '—'}{R}")
if bat_pct is not None:
    print(f"  {D}│{R} {Y}{'Battery':<10}{R} {pbar(bat_pct)} {T}{bat_pct}% · {bat_temp}°C{R}")
else:
    print(f"  {D}│{R} {Y}{'Battery':<10}{R} {pbar(None)} {D}Termux:API belum diizinkan{R}")
print(f"  {D}│{R} {Y}{'Local IP':<10}{R} {T}{ip}{R}")

print()
print(f"  {M}{B}◆ ACTIVITY{R}")
print(f"  {D}│{R} {Y}Commands{R} {T}{cmd_n}{R}   {D}·{R}   {Y}AI Reply{R} {T}{ai_n}{R}   {D}·{R}   {Y}Sessions{R} {T}{sess}{R}")

print()
print(f"{D}{LINE}{R}")
print()
