#!/usr/bin/env python3
import json
import subprocess
import time
import urllib.parse
import urllib.request

def load_env(path="/home/ubuntu/.monitor.env"):
    env = {}
    with open(path, "r") as f:
        for line in f:
            line = line.strip()
            if "=" in line and not line.startswith("#"):
                k, v = line.split("=", 1)
                env[k.strip()] = v.strip().strip('"').strip("'")
    return env

cfg = load_env()
TOKEN = cfg["TG_BOT_TOKEN"]
CHAT_ID = str(cfg["TG_CHAT_ID"])
BASE_URL = f"https://api.telegram.org/bot{TOKEN}"

def send_msg(chat_id, text):
    data = urllib.parse.urlencode({
        "chat_id": chat_id,
        "text": text
    }).encode("utf-8")
    req = urllib.request.Request(f"{BASE_URL}/sendMessage", data=data)
    urllib.request.urlopen(req, timeout=15)

def get_status():
    cmd = """
    echo "📊 Status Server ubuntu-apps"
    echo "• RAM: $(free -h | awk '/Mem:/ {print $3 " / " $2}')"
    echo "• Disk (/): $(df -h / | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}')"
    echo "• Uptime: $(uptime -p)"
    echo "• Container Aktif: $(docker ps -q | wc -l)"
    echo ""
    echo "Daftar Container:"
    docker ps --format "• {{.Names}}: {{.Status}}"
    """
    return subprocess.check_output(cmd, shell=True, executable="/bin/bash", text=True).strip()

def main():
    offset = 0
    while True:
        try:
            url = f"{BASE_URL}/getUpdates?timeout=10&offset={offset}"
            with urllib.request.urlopen(url, timeout=15) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            for update in data.get("result", []):
                offset = update["update_id"] + 1
                msg = update.get("message", {})
                sender_id = str(msg.get("chat", {}).get("id", ""))
                text = msg.get("text", "").strip()

                if sender_id == CHAT_ID and text.startswith("/status"):
                    send_msg(CHAT_ID, get_status())
        except Exception as e:
            print(f"Error: {e}", flush=True)
            time.sleep(2)

if __name__ == "__main__":
    main()
