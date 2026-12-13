#!/data/data/com.termux/files/usr/bin/sh
# Roda no boot do Android (Termux:Boot).
# Sobe o File Browser nativo no Termux numa sessao tmux, servindo so ~/drive.

termux-wake-lock

# da tempo do sistema/rede acordar
sleep 20

# ja tem sessao? nao duplica
if tmux has-session -t filebrowser 2>/dev/null; then
  exit 0
fi

tmux new-session -d -s filebrowser "cd ~/projetos/filebrowser && ./filebrowser -d ./filebrowser.db"
