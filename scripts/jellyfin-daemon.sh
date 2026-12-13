#!/usr/bin/env bash
# Daemon do Jellyfin: roda o servidor e reinicia se ele cair.
# Feito pra ser chamado de dentro do proot (via proot-distro login).
BASE="/root/projetos"
DATA="$BASE/jellyfin-data"
BIN="$BASE/jellyfin-server/jellyfin"

export JELLYFIN_DATA_DIR="$DATA"
export JELLYFIN_CONFIG_DIR="$DATA/config"
export JELLYFIN_CACHE_DIR="$DATA/cache"
export JELLYFIN_LOG_DIR="$DATA/log"
export LANG=C.UTF-8

mkdir -p "$DATA/log" "$DATA/config" "$DATA/cache"
LOG="$DATA/boot.log"
cd "$BIN" || exit 1

while true; do
  echo "[$(date -Is)] daemon: iniciando jellyfin (pid $$)" >> "$LOG"
  ./jellyfin >> "$LOG" 2>&1
  rc=$?
  echo "[$(date -Is)] daemon: jellyfin saiu (rc=$rc); reiniciando em 10s" >> "$LOG"
  sleep 10
done
