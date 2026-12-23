#!/usr/bin/env bash
# Author: Erling Wulf Weinreich (0xWulf) <dev@0xwulf.dev>
# Description: Render a smooth, supersampled FFmpeg ease-out zoom intro video
#              and optional looping WebP preview from the Oppacrypt wallpaper.
# Modified: 2026-12-23

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

INPUT="$REPO_ROOT/backgrounds/01-oppacrypt.jpeg"
OUTPUT="${XDG_CACHE_HOME:-$HOME/.cache}/omarchy/oppacrypt/01-oppacrypt-zoom.mp4"
RES="1920x1080"
FPS="60"
DURATION="5.0"
ZOOM="1.12"
DIRECTION="settle"
SUPERSAMPLE="3"
PREVIEW_WEBP=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: render-zoom-intro.sh [options]

Options:
  --input PATH         Source wallpaper image (default: backgrounds/01-oppacrypt.jpeg)
  --out PATH           Output MP4 path (default: ~/.cache/omarchy/oppacrypt/01-oppacrypt-zoom.mp4)
  --res WxH            Output resolution, e.g. 1920x1080, 2560x1440, 3840x2160 (default: 1920x1080)
  --fps N              Output frame rate (default: 60)
  --duration SEC       Clip duration in seconds (default: 5.0)
  --zoom FACTOR        Peak zoom factor > 1.0 (default: 1.12)
  --direction MODE     "settle" (1.12x -> 1.00x, matches static wallpaper cleanly)
                       or "in" (1.00x -> 1.12x gentle push-in) (default: settle)
  --supersample N      Supersampling multiplier for jitter-free crop (default: 3)
  --preview-webp PATH  Also render a compact animated WebP preview (768x432, 16fps)
  --dry-run            Print the FFmpeg command without executing it
  -h, --help           Show this help message
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --input) INPUT="$2"; shift 2 ;;
    --out) OUTPUT="$2"; shift 2 ;;
    --res) RES="$2"; shift 2 ;;
    --fps) FPS="$2"; shift 2 ;;
    --duration) DURATION="$2"; shift 2 ;;
    --zoom) ZOOM="$2"; shift 2 ;;
    --direction) DIRECTION="$2"; shift 2 ;;
    --supersample) SUPERSAMPLE="$2"; shift 2 ;;
    --preview-webp) PREVIEW_WEBP="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
done

if ! command -v ffmpeg >/dev/null 2>&1; then
  printf 'Error: ffmpeg is required but not installed.\n' >&2
  exit 1
fi

if [[ ! -f "$INPUT" ]]; then
  printf 'Error: input wallpaper not found: %s\n' "$INPUT" >&2
  exit 1
fi

if [[ ! "$RES" =~ ^([0-9]+)x([0-9]+)$ ]]; then
  printf 'Error: invalid resolution "%s" (expected WxH, e.g. 1920x1080)\n' "$RES" >&2
  exit 1
fi
OUT_W="${BASH_REMATCH[1]}"
OUT_H="${BASH_REMATCH[2]}"
SS_W=$(( OUT_W * SUPERSAMPLE ))
SS_H=$(( OUT_H * SUPERSAMPLE ))

if [[ "$DIRECTION" != "settle" && "$DIRECTION" != "in" ]]; then
  printf 'Error: --direction must be "settle" or "in"\n' >&2
  exit 1
fi

# Total frame count and zoom delta.
TOTAL_FRAMES="$(awk -v d="$DURATION" -v f="$FPS" 'BEGIN { n = int(d * f + 0.5); if (n < 2) n = 2; print n }')"
LAST_FRAME=$(( TOTAL_FRAMES - 1 ))
DELTA="$(awk -v z="$ZOOM" 'BEGIN { printf "%.6f", z - 1.0 }')"

# Cubic ease-out curve evaluated per output frame (on = 0 .. LAST_FRAME) on a
# supersampled canvas so zoompan never exhibits integer-pixel jitter:
#   progress p = on / LAST_FRAME
#   settle: zoom(p) = 1.0 + DELTA * (1 - p)^3       (starts at ZOOM, lands on exact 1.00x static wallpaper)
#   in:     zoom(p) = 1.0 + DELTA * (1 - (1 - p)^3) (starts at 1.00x, eases gently into ZOOM)
# Focal anchor on the guard (0.69, 0.50) so the pull-out reveals the vault door around it.
if [[ "$DIRECTION" == "settle" ]]; then
  Z_EXPR="1+${DELTA}*pow(1-on/${LAST_FRAME}\,3)"
else
  Z_EXPR="1+${DELTA}*(1-pow(1-on/${LAST_FRAME}\,3))"
fi

VF_CHAIN="scale=${SS_W}:${SS_H}:force_original_aspect_ratio=increase:flags=lanczos"
VF_CHAIN="${VF_CHAIN},crop=${SS_W}:${SS_H}"
VF_CHAIN="${VF_CHAIN},zoompan=z='${Z_EXPR}':x='(iw-iw/zoom)*0.69':y='(ih-ih/zoom)*0.50':d=${TOTAL_FRAMES}:s=${OUT_W}x${OUT_H}:fps=${FPS}"
VF_CHAIN="${VF_CHAIN},scale=in_range=pc:out_range=tv,format=yuv420p"

LOG_DIR="$HOME/logs"
mkdir -p "$LOG_DIR" "$(dirname "$OUTPUT")"
LOG_FILE="$LOG_DIR/oppacrypt-render-$(date +%Y%m%d-%H%M%S).log"

CMD=(
  ffmpeg -y -hide_banner -loglevel error -stats
  -i "$INPUT"
  -vf "$VF_CHAIN"
  -frames:v "$TOTAL_FRAMES"
  -c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p -movflags +faststart
  "$OUTPUT"
)

if (( DRY_RUN )); then
  printf '[dry-run] Would execute:\n'
  printf '  %q' "${CMD[@]}"
  printf '\n'
  if [[ -n "$PREVIEW_WEBP" ]]; then
    printf '[dry-run] Would also render animated WebP preview to: %s\n' "$PREVIEW_WEBP"
  fi
  exit 0
fi

printf 'Rendering Oppacrypt zoom intro (%s @ %sfps, %ss / %s frames, %s, %sx, %sx supersample)...\n' \
  "$RES" "$FPS" "$DURATION" "$TOTAL_FRAMES" "$DIRECTION" "$ZOOM" "$SUPERSAMPLE" | tee -a "$LOG_FILE"

"${CMD[@]}" 2>&1 | tee -a "$LOG_FILE"
printf 'Wrote intro video: %s\n' "$OUTPUT" | tee -a "$LOG_FILE"

if [[ -n "$PREVIEW_WEBP" ]]; then
  mkdir -p "$(dirname "$PREVIEW_WEBP")"
  # Compact looping WebP preview (< 3 MB) suitable for GitHub README embedding.
  ffmpeg -y -hide_banner -loglevel error \
    -i "$OUTPUT" \
    -vf "fps=16,scale=768:432:flags=lanczos,tpad=stop_mode=clone:stop_duration=0.8" \
    -c:v libwebp -lossless 0 -compression_level 5 -q:v 65 -loop 0 \
    "$PREVIEW_WEBP" 2>&1 | tee -a "$LOG_FILE"
  printf 'Wrote WebP preview: %s\n' "$PREVIEW_WEBP" | tee -a "$LOG_FILE"
fi
