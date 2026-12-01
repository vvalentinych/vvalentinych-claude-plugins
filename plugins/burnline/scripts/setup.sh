#!/usr/bin/env bash
# Usage: setup.sh <install|uninstall|sync|status>
# Copies burnline to a stable path (plugin cache paths change on every update)
# and points statusLine in ~/.claude/settings.json at it.
set -euo pipefail

PLUGIN_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CLAUDE_DIR=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
TARGET_DIR="$CLAUDE_DIR/burnline"
TARGET="$TARGET_DIR/burnline.sh"
SETTINGS="$CLAUDE_DIR/settings.json"

need_jq() { command -v jq >/dev/null || { echo "burnline: jq is required (install it via your package manager)" >&2; exit 1; }; }

sync_script() {
  mkdir -p "$TARGET_DIR"
  cp "$PLUGIN_ROOT/scripts/burnline.sh" "$TARGET"
  chmod +x "$TARGET"
}

current_cmd() { [ -f "$SETTINGS" ] && jq -r '.statusLine.command // empty' "$SETTINGS" || true; }

write_settings() { # jq args... — rewrite settings.json atomically
  local tmp; tmp=$(mktemp "$SETTINGS.XXXXXX")
  if jq "$@" "$SETTINGS" > "$tmp"; then mv "$tmp" "$SETTINGS"; else rm -f "$tmp"; exit 1; fi
}

case "${1:-}" in
  install)
    need_jq
    sync_script
    mkdir -p "$CLAUDE_DIR"; [ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
    prev=$(current_cmd)
    if [ -n "$prev" ] && [ "$prev" != "$TARGET" ]; then
      cp "$SETTINGS" "$SETTINGS.burnline.bak"
      echo "Previous statusLine command: $prev (settings backed up to $SETTINGS.burnline.bak)"
    fi
    write_settings --arg cmd "$TARGET" '.statusLine = {type: "command", command: $cmd, padding: 0}'
    echo "Installed: statusLine -> $TARGET"
    ;;
  uninstall)
    need_jq
    if [ "$(current_cmd)" = "$TARGET" ]; then
      write_settings 'del(.statusLine)'
      echo "Removed burnline from statusLine in $SETTINGS"
    else
      echo "statusLine does not point to burnline; settings left unchanged"
    fi
    rm -rf "$TARGET_DIR"
    if [ -f "$SETTINGS.burnline.bak" ]; then echo "Previous settings backup: $SETTINGS.burnline.bak"; fi
    ;;
  sync)
    # SessionStart hook: refresh the copy only if the user has installed it.
    if [ -f "$TARGET" ]; then sync_script; fi
    ;;
  status)
    cmd=$(current_cmd || true)
    if [ "$cmd" = "$TARGET" ]; then echo "burnline is active: statusLine -> $cmd"
    else echo "burnline is not active; statusLine command: ${cmd:-none}"; fi
    [ -f "$TARGET" ] && echo "Installed copy: $TARGET" || echo "Not installed"
    ;;
  *) echo "usage: setup.sh <install|uninstall|sync|status>" >&2; exit 1 ;;
esac
