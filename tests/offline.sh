#!/usr/bin/env bash
# Offline checks for SMsh.sh. Nothing here sends a message or touches the
# network: msmtp and curl are replaced by stubs that only record their calls.
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin" "$work/home"

cat >"$work/bin/msmtp" <<STUB
#!/bin/sh
echo "\$@" >>"$work/msmtp.calls"
exit 0
STUB
cat >"$work/bin/curl" <<STUB
#!/bin/sh
echo "curl must not be called" >&2
exit 1
STUB
chmod +x "$work/bin/msmtp" "$work/bin/curl"

fail=0
# run <expected rc> <expected output substring> -- args...
run() {
  local want_rc=$1 want_out=$2 rc=0 out
  shift 3
  out=$(env -i PATH="$work/bin:/usr/bin:/bin" HOME="$work/home" bash ./SMsh.sh "$@" 2>&1) || rc=$?
  if [[ $rc -ne $want_rc || "$out" != *"$want_out"* ]]; then
    echo "FAIL: SMsh.sh $* (rc=$rc, want $want_rc; want output containing '$want_out')"
    fail=1
  else
    echo "ok:   SMsh.sh $*"
  fi
}

run 0 "Usage:"                         -- --help
run 0 "SMsh.sh v"                      -- --version
run 1 "Usage:"                         --
run 1 "Option -m needs a value"        -- -m
run 1 "Bad repeat"                     -- --dry-run -r 0 1234567890
run 1 "Bad carrier domain"             -- --dry-run -c vtext.com 1234567890
run 1 "Bad temp-email interval"        -- --dry-run -T soon 1234567890
run 1 "Invalid input"                  -- --dry-run 12345
run 0 "[DRY RUN]"                      -- --dry-run 1234567890
run 0 "1234567890@vtext.com"           -- --dry-run -c @vtext.com -r 2 1234567890

printf '1234567890\n\n0987654321\n' >"$work/numbers.txt"
run 0 "0987654321@vtext.com"           -- --dry-run -c @vtext.com "$work/numbers.txt"

if [[ -e "$work/msmtp.calls" ]]; then
  echo "FAIL: msmtp was called during a dry run"
  fail=1
fi
exit "$fail"
