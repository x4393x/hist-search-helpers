# shellcheck shell=bash
# Source from ~/.bashrc to keep stamped history and get the hs helper.

HISTTIMEFORMAT='%Y-%m-%d %H:%M:%S '
HISTSIZE=20000
HISTFILESIZE=40000
HISTCONTROL=ignoredups:erasedups
shopt -s histappend

: "${HIST_SEARCH_ROOT:=$HOME/hist-search-helpers}"
export HIST_SEARCH_ROOT

hs() {
  local bin="$HIST_SEARCH_ROOT/bin/hist-search"
  if [ ! -x "$bin" ]; then
    printf 'hist-search not found at %s\n' "$bin" >&2
    return 1
  fi
  "$bin" "$@"
}
