#!/data/data/com.termux/files/usr/bin/sh
# Roda no boot do Android (Termux:Boot).
# Sobe o Jellyfin dentro do container "debian" numa sessão tmux.

termux-wake-lock

# dá tempo do sistema/rede acordar
sleep 20

# já tem sessão? não duplica
if tmux has-session -t jellyfin 2>/dev/null; then
  exit 0
fi

tmux new-session -d -s jellyfin 'proot-distro login debian --termux-home -- /root/projetos/jellyfin-daemon.sh'
