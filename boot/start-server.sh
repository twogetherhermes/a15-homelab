#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sshd
tmux new-session -d -s qbittorrent "proot-distro login debian --termux-home -- qbittorrent-nox --confirm-legal-notice --webui-port=8080"
