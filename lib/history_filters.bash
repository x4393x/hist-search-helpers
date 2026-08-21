# shellcheck shell=bash
# Shared helpers for bin/hist-search, bin/hist-archive and the test suite.

hist_trim() {
  local value=${1:-}
  value=${value#"${value%%[![:space:]]*}"}
  value=${value%"${value##*[![:space:]]}"}
  printf '%s' "$value"
}

hist_toml_get() {
  # hist_toml_get <file> <section> <key>
  local file=${1:-} section=${2:-} key=${3:-}
  local line current="" value
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%%#*}
    line=$(hist_trim "$line")
    [ -n "$line" ] || continue
    case "$line" in
      \[*\])
        current=${line:1:${#line}-2}
        current=$(hist_trim "$current")
        continue
        ;;
    esac
    [ "$current" = "$section" ] || continue
    case "$line" in
      "$key"=*)
        value=$(hist_trim "${line#*=}")
        value=${value%\"}
        value=${value#\"}
        printf '%s\n' "$value"
        return 0
        ;;
    esac
  done <"$file"
  return 1
}

hist_parse_records() {
  # Emits one epoch<TAB>command record per history entry.
  local file=${1:-} line epoch=0
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      '#'[0-9]*)
        epoch=${line#\#}
        continue
        ;;
    esac
    [ -n "$line" ] || continue
    printf '%s\t%s\n' "$epoch" "$line"
    epoch=0
  done <"$file"
}

hist_dedupe() {
  # Keeps the newest record for each command, in first-seen order.
  awk -F '\t' '
    {
      if (!($2 in seen)) {
        order[++total] = $2
      }
      seen[$2] = $0
    }
    END {
      for (i = 1; i <= total; i++) {
        print seen[order[i]]
      }
    }
  '
}

hist_filter_pattern() {
  local pattern=${1:-}
  if [ -z "$pattern" ]; then
    cat
    return 0
  fi
  grep -i -F -- "$pattern" || true
}

hist_format_ts() {
  local epoch=${1:-0} format=${2:-%Y-%m-%dT%H:%M:%S} rendered
  case "$epoch" in
    ''|0)
      printf '%s' '-'
      return 0
      ;;
  esac
  if rendered=$(date -u -d "@$epoch" "+$format" 2>/dev/null); then
    printf '%s' "$rendered"
  else
    printf '%s' "$epoch"
  fi
}
