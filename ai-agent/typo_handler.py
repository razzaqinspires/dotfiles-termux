#!/usr/bin/env python3
import sys, subprocess, difflib, os, tempfile

query = " ".join(sys.argv[1:])
if not query.strip(): sys.exit(0)
cmd = query.split()[0]

res = subprocess.run(["bash", "-c", "compgen -c"], capture_output=True, text=True)
commands = list(set(res.stdout.splitlines()))
matches = difflib.get_close_matches(cmd, commands, n=1, cutoff=0.5)

if matches:
    match = matches[0]
    ratio = difflib.SequenceMatcher(None, cmd, match).ratio() * 100
    corrected_cmd = query.replace(cmd, match, 1)

    if ratio > 50:
        options = [
            f"✅ Jalankan: {corrected_cmd}  (Akurasi: {ratio:.0f}%)",
            f"❌ Batal (Abaikan)"
        ]
        
        if subprocess.run(["bash", "-c", "command -v gum"], capture_output=True).returncode == 0:
            try:
                with tempfile.NamedTemporaryFile(delete=False) as tf:
                    tf_name = tf.name
                gum_cmd = ["gum", "choose", "--header", f"Sepertinya Anda salah ketik '{cmd}'...", "--cursor.foreground", "#cba6f7", "--header.foreground", "#f9e2af"]
                gum_cmd.extend(options)
                with open(tf_name, "w") as outfile:
                    subprocess.run(gum_cmd, stdout=outfile)
                with open(tf_name, "r") as infile:
                    choice = infile.read().strip()
                os.remove(tf_name)
                
                if choice.startswith("✅"):
                    os.system(corrected_cmd)
                # Jika Batal, tidak melakukan apa-apa (kembali ke prompt)
                sys.exit(0)
            except Exception:
                pass
                
        # Fallback teks jika gum tidak ada
        print(f"\033[33m[System] Mungkin maksudmu '{match}'? ({ratio:.0f}% cocok)\033[0m")
        confirm = input("Jalankan? (y/N): ")
        if confirm.lower() == 'y': os.system(corrected_cmd)
        sys.exit(0)

# Jika tidak ada typo yang mirip, langsung ke Chat NEXUS
os.system(f'python3 ~/dotfiles/ai-agent/chat.py "{query}"')
