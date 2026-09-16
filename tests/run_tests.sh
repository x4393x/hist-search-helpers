#!/usr/bin/env bash
# Checks for the history search helpers; plain bash, no test framework.
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

failures=0

check() {
  local label=$1 expected=$2 actual=$3
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

for script in bin/hist-search lib/history_filters.bash bash/history.bash; do
  bash -n "$ROOT_DIR/$script"
done
printf 'ok   syntax\n'

cat >"$TMP_DIR/history" <<'HIST'
#1700000000
git status
#1700000100
ls -la
#1700000200
git status
#1700000300
grep -R history src
#1700000400
ls
HIST

python3 - "$ROOT_DIR/config/history.toml" <<'PY'
import sys

try:
    import tomllib
except ModuleNotFoundError:
    print("ok   config (tomllib unavailable)")
    raise SystemExit(0)

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

assert data["search"]["dedupe"] is True
assert data["timestamps"]["enabled"] is True
assert data["archive"]["keep_days"] >= 1
print("ok   config")
PY

run() {
  "$ROOT_DIR/bin/hist-search" -f "$TMP_DIR/history" -c "$ROOT_DIR/config/history.toml" "$@"
}

check "dedupe keeps one copy" "1" "$(run git | wc -l | tr -d ' ')"
check "newest stamp wins" "2023-11-14T22:16:40" "$(run git | cut -f1)"
check "limit caps output" "2" "$(run -n 2 | wc -l | tr -d ' ')"
check "short commands dropped" "0" "$(run ls | grep -c '^ls$' || true)"
check "timestamp column hidden" "-" "$(run --no-timestamps grep | cut -f1)"

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all checks passed\n'
