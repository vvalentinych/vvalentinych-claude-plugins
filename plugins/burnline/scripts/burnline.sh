#!/usr/bin/env bash
# burnline for Claude Code: model · dir · context bar · cost · rate-limit bars.
# Receives session JSON on stdin; prints one line with ANSI colors.
input=$(cat)
# Set BURNLINE_DEBUG=1 to keep the last payload for inspecting field names.
[ -n "${BURNLINE_DEBUG:-}" ] && printf '%s' "$input" > "${TMPDIR:-/tmp}/burnline-last.json" 2>/dev/null

j() { printf '%s' "$input" | jq -r "$1" 2>/dev/null; }

RESET=$'\e[0m'; DIM=$'\e[2m'; BOLD=$'\e[1m'
GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RED=$'\e[31m'; CYAN=$'\e[36m'; GRAY=$'\e[90m'

color_for() { # percent -> color
  local p=${1%.*}
  if   [ "$p" -ge 80 ]; then printf '%s' "$RED"
  elif [ "$p" -ge 50 ]; then printf '%s' "$YELLOW"
  else printf '%s' "$GREEN"; fi
}

bar() { # percent [width] -> colored bar + percent
  local p=${1%.*} w=${2:-10} filled empty c s=""
  [ "$p" -gt 100 ] && p=100
  filled=$(( (p * w + 50) / 100 )); empty=$(( w - filled ))
  c=$(color_for "$p")
  for ((i=0; i<filled; i++)); do s+="█"; done
  s="${c}${s}${GRAY}"
  for ((i=0; i<empty; i++)); do s+="░"; done
  printf '%s%s %s%d%%%s' "$s" "$RESET" "$c" "$p" "$RESET"
}

k() { awk -v n="$1" 'BEGIN{ if (n>=1000000) printf "%gM", n/1000000; else printf "%dk", n/1000 }'; }

until_reset() { # epoch -> "2h15m" / "3d4h"
  local now d h m; now=$(date +%s); d=$(( $1 - now )); [ "$d" -lt 0 ] && d=0
  if [ "$d" -ge 86400 ]; then printf '%dd %dh' $((d/86400)) $((d%86400/3600))
  else h=$((d/3600)); m=$((d%3600/60)); [ "$h" -gt 0 ] && printf '%dh %02dm' "$h" "$m" || printf '%dm' "$m"; fi
}

model=$(j '.model.display_name // .model.id // "?"')
cost=$(j '.cost.total_cost_usd // empty')
ctx_pct=$(j '.context_window.used_percentage // empty')
ctx_size=$(j '.context_window.context_window_size // empty')
ctx_used=$(j '(.context_window.current_usage // {}) as $u
  | (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0))
  | if . > 0 then . else empty end')
if [ -z "$ctx_pct" ] && [ -n "$ctx_used" ] && [ -n "$ctx_size" ] && [ "$ctx_size" -gt 0 ] 2>/dev/null; then
  ctx_pct=$(( ctx_used * 100 / ctx_size ))
fi
h5=$(j '.rate_limits.five_hour.used_percentage // empty')
h5r=$(j '.rate_limits.five_hour.resets_at // empty')
d7=$(j '.rate_limits.seven_day.used_percentage // empty')
d7r=$(j '.rate_limits.seven_day.resets_at // empty')

SEP=" ${GRAY}│${RESET} "
out="${BOLD}${CYAN}${model}${RESET}"
if [ -n "$ctx_pct" ]; then
  out+="${SEP}${DIM}Context Window${RESET} $(bar "$ctx_pct")"
  [ -n "$ctx_used" ] && [ -n "$ctx_size" ] && out+="   $(k "$ctx_used")${DIM}/${RESET}$(k "$ctx_size")"
fi
[ -n "$cost" ] && out+="${SEP}\$$(printf '%.2f' "$cost")"
if [ -n "$h5" ]; then
  out+="${SEP}${DIM}5-Hour Limit${RESET} $(bar "$h5" 8)"
  [ -n "$h5r" ] && out+=" ${DIM}(resets in${RESET} $(until_reset "$h5r")${DIM})${RESET}"
fi
if [ -n "$d7" ]; then
  out+="${SEP}${DIM}Weekly Limit${RESET} $(bar "$d7" 8)"
  [ -n "$d7r" ] && out+=" ${DIM}(resets in${RESET} $(until_reset "$d7r")${DIM})${RESET}"
fi
# Second line: zero-width space, so the UI keeps an empty spacer row.
printf '%s\n\u200b' "$out"
