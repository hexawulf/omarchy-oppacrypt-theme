#!/usr/bin/env bash
# Author: Erling Wulf Weinreich (0xWulf) <dev@0xwulf.dev>
# Description: Install the Oppacrypt vault-guard Fastfetch theme and wire an
#              Omarchy theme-set.d hook so it activates automatically with oppacrypt
#              and restores the user's default Fastfetch config on other themes.
# Modified: 2026-12-23

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

FF_DIR="$HOME/.config/fastfetch"
FF_CONFIG="$FF_DIR/config.jsonc"
FF_DEFAULT="$FF_DIR/default.jsonc"
THEME_FF_DIR="$FF_DIR/themes/oppacrypt"
HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"
HOOK_FILE="$HOOK_DIR/25-fastfetch-theme"

DRY_RUN=0
UNINSTALL=0

usage() {
  cat <<'EOF'
Usage: install-hook.sh [options]

Options:
  --uninstall   Restore default Fastfetch config and remove the Oppacrypt Fastfetch files
  --dry-run     Print actions without changing files
  -h, --help    Show this help message
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --uninstall) UNINSTALL=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
done

if (( UNINSTALL )); then
  if (( DRY_RUN )); then
    printf '[dry-run] Would remove %s and %s\n' "$THEME_FF_DIR" "$HOOK_FILE"
    printf '[dry-run] Would restore %s -> %s if present\n' "$FF_DEFAULT" "$FF_CONFIG"
    exit 0
  fi
  rm -rf "$THEME_FF_DIR"
  if [[ -L "$FF_CONFIG" ]]; then
    TARGET="$(readlink -f "$FF_CONFIG" 2>/dev/null || true)"
    if [[ "$TARGET" == "$THEME_FF_DIR/"* || ! -e "$FF_CONFIG" ]]; then
      rm -f "$FF_CONFIG"
      if [[ -f "$FF_DEFAULT" ]]; then
        mv "$FF_DEFAULT" "$FF_CONFIG"
      fi
    fi
  fi
  # Only remove the shared hook if no other theme fastfetch configs remain.
  if [[ ! -d "$FF_DIR/themes" ]] || [[ -z "$(find "$FF_DIR/themes" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)" ]]; then
    rm -f "$HOOK_FILE"
  fi
  printf 'Removed Oppacrypt Fastfetch theme and restored default configuration.\n'
  exit 0
fi

if (( DRY_RUN )); then
  printf '[dry-run] Would install Oppacrypt Fastfetch theme into %s\n' "$THEME_FF_DIR"
  printf '[dry-run] Would preserve existing %s at %s\n' "$FF_CONFIG" "$FF_DEFAULT"
  printf '[dry-run] Would install Omarchy hook at %s\n' "$HOOK_FILE"
  exit 0
fi

mkdir -p "$THEME_FF_DIR" "$HOOK_DIR"

# Preserve the user's original config.jsonc once before symlinking.
if [[ -f "$FF_CONFIG" && ! -L "$FF_CONFIG" && ! -f "$FF_DEFAULT" ]]; then
  cp -a "$FF_CONFIG" "$FF_DEFAULT"
fi

cp -f "$SCRIPT_DIR/config.jsonc" "$THEME_FF_DIR/config.jsonc"
cp -f "$SCRIPT_DIR/logo.txt" "$THEME_FF_DIR/logo.txt"

cat > "$HOOK_FILE" <<'EOF'
#!/usr/bin/env bash
# Author: Erling Wulf Weinreich (0xWulf) <dev@0xwulf.dev>
# Description: Omarchy theme-set hook that switches ~/.config/fastfetch/config.jsonc
#              to a theme-matched Fastfetch config when present, or falls back to default.jsonc.
# Modified: 2026-12-23

set -euo pipefail

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
  shift
fi

THEME_SLUG="${1:-}"
if [[ -z "$THEME_SLUG" && -f "$HOME/.local/state/omarchy/current/theme.name" ]]; then
  THEME_SLUG="$(<"$HOME/.local/state/omarchy/current/theme.name")"
fi
THEME_SLUG="${THEME_SLUG,,}"
THEME_SLUG="${THEME_SLUG// /-}"

FF_DIR="$HOME/.config/fastfetch"
FF_CONFIG="$FF_DIR/config.jsonc"
FF_DEFAULT="$FF_DIR/default.jsonc"
THEME_CONFIG="$FF_DIR/themes/${THEME_SLUG}/config.jsonc"
LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/omarchy-fastfetch-hook-$(date +%Y%m%d).log"

mkdir -p "$FF_DIR" "$LOG_DIR"

if [[ -f "$THEME_CONFIG" ]]; then
  TARGET="$THEME_CONFIG"
elif [[ -f "$FF_DEFAULT" ]]; then
  TARGET="$FF_DEFAULT"
else
  exit 0
fi

if (( DRY_RUN )); then
  printf '[dry-run] theme=%s -> %s -> %s\n' "$THEME_SLUG" "$FF_CONFIG" "$TARGET"
  exit 0
fi

# Preserve an unmanaged user config before replacing with a symlink.
if [[ -f "$FF_CONFIG" && ! -L "$FF_CONFIG" && ! -f "$FF_DEFAULT" ]]; then
  cp -a "$FF_CONFIG" "$FF_DEFAULT"
fi

ln -sfn "$TARGET" "$FF_CONFIG"
printf '[%s] theme=%s -> %s\n' "$(date -Iseconds)" "$THEME_SLUG" "$TARGET" >> "$LOG_FILE"
EOF
chmod +x "$HOOK_FILE"

# Apply immediately for the currently active Omarchy theme.
"$HOOK_FILE"

printf 'Installed Oppacrypt Fastfetch theme: %s\n' "$THEME_FF_DIR"
printf 'Installed Omarchy theme-set hook: %s\n' "$HOOK_FILE"
printf 'Active Fastfetch config: %s -> %s\n' "$FF_CONFIG" "$(readlink -f "$FF_CONFIG" 2>/dev/null || echo "$FF_CONFIG")"
