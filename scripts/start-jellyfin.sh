#!/usr/bin/env bash
# Sobe o Jellyfin (binário arm64) em modo background.
set -e

BASE="/root/projetos"
BIN="$BASE/jellyfin-server/jellyfin"
DATA="$BASE/jellyfin-data"

export JELLYFIN_DATA_DIR="$DATA"
export JELLYFIN_CONFIG_DIR="$DATA/config"
export JELLYFIN_CACHE_DIR="$DATA/cache"
export JELLYFIN_LOG_DIR="$DATA/log"

mkdir -p "$DATA/log" "$DATA/config" "$DATA/cache"

if pgrep -x jellyfin >/dev/null 2>&1; then
  echo "Jellyfin já está rodando (pid $(pgrep -x jellyfin))."
  exit 0
fi

cd "$BIN"
nohup ./jellyfin >> "$DATA/boot.log" 2>&1 &
echo "Jellyfin iniciado (pid $!). Log: $DATA/boot.log"

# espera a porta responder
for _ in $(seq 1 45); do
  if curl -s -o /dev/null http://127.0.0.1:8096/System/Info/Public; then
    echo "OK: http://<ip-do-a15>:8096"
    exit 0
  fi
  sleep 2
done
echo "AVISO: não respondeu em 90s, confira $DATA/boot.log" >&2
exit 1
