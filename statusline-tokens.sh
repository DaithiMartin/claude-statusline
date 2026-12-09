#!/usr/bin/env bash
# Claude Code status line: model, session tokens in/out/total, and a
# context-window bar. Claude Code pipes session JSON to stdin on each refresh.

input=$(cat)

IFS=$'\t' read -r model total_in total_out used_pct <<<"$(
  printf '%s' "$input" | jq -r '[
    (.model.display_name // "unknown"),
    (.context_window.total_input_tokens // 0),
    (.context_window.total_output_tokens // 0),
    (.context_window.used_percentage // "")
  ] | @tsv'
)"

total_in=${total_in:-0}
total_out=${total_out:-0}
total=$(( total_in + total_out ))

# 1234567 -> 1,234,567 (works with both macOS and GNU tools)
fmt_num() {
  awk -v n="$1" 'BEGIN {
    s = sprintf("%d", n); out = ""
    while (length(s) > 3) { out = "," substr(s, length(s) - 2) out; s = substr(s, 1, length(s) - 3) }
    print s out
  }'
}

# 20-character bar for the share of the context window in use
if [ -n "$used_pct" ]; then
  ctx_part=$(awk -v p="$used_pct" 'BEGIN {
    f = int(p / 100 * 20); if (f > 20) f = 20; if (f < 0) f = 0
    bar = ""; for (i = 0; i < 20; i++) bar = bar (i < f ? "#" : "-")
    printf "[%s] %.1f%%", bar, p
  }')
else
  ctx_part="[--------------------] --%"
fi

printf "\033[2m%s  in:%s out:%s total:%s  %s\033[0m" \
  "$model" "$(fmt_num "$total_in")" "$(fmt_num "$total_out")" "$(fmt_num "$total")" "$ctx_part"
