#!/usr/bin/env bash
# Author: Erling Wulf Weinreich (0xWulf) <dev@0xwulf.dev>
# Description: Play the Oppacrypt FFmpeg zoom intro on the Wayland wallpaper
#              layer (via Omarchy owe or mpvpaper fallback), then exit cleanly.
# Modified: 2026-12-23

set -euo pipefail

VIDEO="${XDG_CACHE_HOME:-$HOME/.cache}/omarchy/oppacrypt/01-oppacrypt-zoom.mp4"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: play-zoom-on-load.sh [options]

Options:
  --video PATH   Path to rendered MP4 intro (default: ~/.cache/omarchy/oppacrypt/01-oppacrypt-zoom.mp4)
  --dry-run      Print which player would run without playing
  -h, --help     Show this help message
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --video) VIDEO="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
done

LOG_DIR="$HOME/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/oppacrypt-zoom-$(date +%Y%m%d).log"

log() {
  printf '[%s] %s\n' "$(date -Iseconds)" "$*" >> "$LOG_FILE"
}

if [[ ! -f "$VIDEO" ]]; then
  log "SKIP: intro video not found at $VIDEO"
  exit 0
fi

# Respect Omarchy's built-in intro toggle when present.
if [[ -f "$HOME/.local/state/omarchy/toggles/background-intros-off" ]]; then
  log "SKIP: Omarchy background intros are toggled off"
  exit 0
fi

if command -v owe >/dev/null 2>&1 && timeout 1 owe status >/dev/null 2>&1; then
  if (( DRY_RUN )); then
    printf '[dry-run] Would play via owe: owe intro --start first-frame %q\n' "$VIDEO"
    exit 0
  fi
  log "PLAY (owe): $VIDEO"
  owe intro --start first-frame "$VIDEO" >> "$LOG_FILE" 2>&1 || true
  log "DONE (owe): $VIDEO"
  exit 0
fi

if command -v mpvpaper >/dev/null 2>&1; then
  DURATION="3.2"
  if command -v ffprobe >/dev/null 2>&1; then
    PROBED="$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$VIDEO" 2>/dev/null || true)"
    if [[ -n "$PROBED" ]]; then
      DURATION="$(awk -v d="$PROBED" 'BEGIN { printf "%.2f", d + 0.25 }')"
    fi
  fi

  if (( DRY_RUN )); then
    printf '[dry-run] Would play via mpvpaper for %ss: mpvpaper -o "no-audio no-loop keep-open=no" ALL %q\n' \
      "$DURATION" "$VIDEO"
    exit 0
  fi

  log "PLAY (mpvpaper, ${DURATION}s): $VIDEO"
  mpvpaper -o "no-audio no-loop keep-open=no" ALL "$VIDEO" >> "$LOG_FILE" 2>&1 &
  PLAYER_PID=$!
  sleep "$DURATION"
  if kill -0 "$PLAYER_PID" 2>/dev/null; then
    kill "$PLAYER_PID" 2>/dev/null || true
    wait "$PLAYER_PID" 2>/dev/null || true
  fi
  log "DONE (mpvpaper): $VIDEO"
  exit 0
fi

log "SKIP: neither owe nor mpvpaper is available; static wallpaper remains active"
if (( DRY_RUN )); then
  printf '[dry-run] No supported wallpaper player (owe or mpvpaper) found; would skip gracefully.\n'
fi
exit 0
