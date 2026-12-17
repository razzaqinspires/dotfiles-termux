#!/usr/bin/env python3
import sys, subprocess, difflib, os, tempfile, shutil

query = " ".join(sys.argv[1:])
if not query.strip(): sys.exit(0)
cmd = query.split()[0]

def is_termux():
    return os.path.isdir("/data/data/com.termux")

# Perintah Linux yang tidak berlaku di Termux (dengan panduan)
TERMUX_GUIDE = {
    "sudo":      "Termux tidak punya sudo. Kamu sudah berjalan sebagai user biasa tanpa perlu eskalasi.",
    "systemctl": "Termux tidak memakai systemd. Gunakan 'sv up <nama>' (termux-services) atau jalankan via 'tmux'.",
    "service":   "Termux tidak memakai systemd/service. Gunakan 'sv up/down' atau 'tmux new -s nama'.",
    "systemd":   "Termux tidak memakai systemd.",
    "apt":       "Di Termux gunakan 'pkg install', bukan 'apt'.",
    "apt-get":   "Di Termux gunakan 'pkg install', bukan 'apt-get'.",
}

LINUX_GUIDE = {
    "sudo":      "sudo belum terpasang. Coba: apt install sudo (Ubuntu/Debian).",
    "systemctl": "systemd tidak berjalan (mungkin container/minimal).",
}

# Bypass: perintah Linux yang memang tidak berlaku di lingkungan ini
if cmd in TERMUX_GUIDE and is_termux():
    print(f"\033[1;33m[System] '{cmd}' tidak tersedia di Termux.\033[0m")
    print(f"  💡 {TERMUX_GUIDE[cmd]}")
    sys.exit(0)

if cmd in LINUX_GUIDE and not is_termux():
    print(f"\033[1;33m[System] '{cmd}' tidak ditemukan.\033[0m")
    print(f"  💡 {LINUX_GUIDE[cmd]}")
    sys.exit(0)

# Cek typo
res = subprocess.run(["bash", "-c", "compgen -c"], capture_output=True, text=True)
commands = list(set(res.stdout.splitlines()))
matches = difflib.get_close_matches(cmd, commands, n=1, cutoff=0.65)

if matches:
    match = matches[0]
    ratio = difflib.SequenceMatcher(None, cmd, match).ratio() * 100
    corrected_cmd = query.replace(cmd, match, 1)
    
    if ratio > 65:
        # Format pendek agar tidak kepotong di layar HP
        opt1 = f"✅ {match} [{ratio:.0f}%]"
        opt2 = "❌ Batal"
        
        if shutil.which("gum"):
            try:
                with tempfile.NamedTemporaryFile(delete=False) as tf:
                    tf_name = tf.name
                gum_cmd = ["gum", "choose", "--header", f"Typo: '{cmd}' → '{match}'",
                           "--cursor.foreground", "#cba6f7"]
                gum_cmd.extend([opt1, opt2])
                with open(tf_name, "w") as outfile:
                    subprocess.run(gum_cmd, stdout=outfile)
                with open(tf_name, "r") as infile:
                    choice = infile.read().strip()
                os.remove(tf_name)
                
                if choice.startswith("✅"):
                    os.system(corrected_cmd)
                sys.exit(0)
            except Exception:
                pass
        
        print(f"\033[33m[System] '{cmd}' → mungkin '{match}' ({ratio:.0f}%)\033[0m")
        confirm = input(f"Jalankan '{corrected_cmd}'? [y/N]: ")
        if confirm.lower() == 'y':
            os.system(corrected_cmd)
        sys.exit(0)

# Bukan typo → chat NEXUS
os.system(f'python3 ~/dotfiles/ai-agent/chat.py "{query}"')
