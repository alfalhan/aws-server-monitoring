# AWS Server Monitoring Bot

Sistem monitoring ringan untuk server AWS EC2 (Ubuntu) menggunakan Telegram Bot tanpa library pihak ketiga tambahan (hanya Python standar & Bash).

## Fitur
- Alert Otomatis (monitor_server.sh): Mengirim peringatan ke Telegram via crontab jika kapasitas disk atau kondisi container melewati batas.
- Cek Status Real-time (bot_status.py): Bot interaktif dua arah dengan perintah /status untuk melihat RAM, Disk, Uptime, dan daftar container Docker aktif.
- Keamanan: Dilengkapi filter TG_CHAT_ID sehingga hanya pemilik server yang dapat meminta status.
- Background Service (monitor-bot.service): Berjalan otomatis menggunakan systemd dan hemat resource (~12 MB RAM).

## Cara Instalasi
1. Salin .env.example menjadi ~/.monitor.env dan isi TG_BOT_TOKEN serta TG_CHAT_ID Anda.
2. Salin monitor-bot.service ke /etc/systemd/system/.
3. Aktifkan service dengan: sudo systemctl daemon-reload && sudo systemctl enable --now monitor-bot.service
