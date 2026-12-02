#!/bin/bash
# Solo lectura. Uso: diagnosticar_wifi.sh [minutos]
MIN="${1:-30}"
case "$MIN" in ''|*[!0-9]*) echo "Uso: $0 [minutos]" >&2; exit 2;; esac

echo "== Equipo"; sw_vers -productVersion; sysctl -n hw.model

TMP="$(mktemp)"; trap 'rm -f "$TMP"' EXIT
/usr/bin/log show --last "${MIN}m" --style compact \
  --predicate 'process == "kernel" OR process == "airportd" OR process == "sharingd"' > "$TMP" || {
  echo "No se pudieron leer los logs" >&2; exit 1; }

echo "== Bloqueos del chip en los últimos ${MIN} min"
grep -c "will watchdog due to" "$TMP"
grep "will watchdog due to" "$TMP" | awk '{print $2}' | sed -n '1p;$p'
grep "will watchdog due to" "$TMP" | sed 's/.*due to: //' | sort | uniq -c

echo "== Caídas de enlace"
grep -c "setLinkStateInternal: on en.* linkState:DOWN" "$TMP"

echo "== Fallos de AirDrop"
grep "AirDrop connection failed" "$TMP" | cut -c1-200 | tail -10

echo "== Capturas guardadas, por fecha"
ls /Library/Logs/CrashReporter/CoreCapture/WiFi 2>/dev/null | cut -c2-11 | sort | uniq -c
exit 0
