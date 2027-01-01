#!/usr/bin/env bash
set -Eeuo pipefail
# Synthetic target guard; replace curl so no HTTP request can be made.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat >"$tmp/bin/curl" <<'FAKE'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$SMOKE_GUARD_MARKER"
exit 99
FAKE
chmod +x "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH" SMOKE_GUARD_MARKER="$tmp/curl-called"
export ADMIN_PASSWORD="synthetic-only"

reject() {
  local url="$1" opt_in="$2" status=0
  rm -f "$SMOKE_GUARD_MARKER"
  BASE_URL="$url" SMOKE_TEST_DISPOSABLE="$opt_in" bash "$root/scripts/smoke-test.sh" >"$tmp/output" 2>&1 || status=$?
  [[ "$status" == 2 && ! -e "$SMOKE_GUARD_MARKER" ]]
}
reject "http://127.0.0.1:3004" ""
reject "https://example.invalid" "YES"
reject "http://127.0.0.1:3004@external.invalid" "YES"
reject "http://127.0.0.1:3004/path" "YES"
reject "http://127.0.0.1:00000" "YES"
reject "http://127.0.0.1:65536" "YES"
status=0
BASE_URL="http://127.0.0.1:3004" SMOKE_TEST_DISPOSABLE=YES bash "$root/scripts/smoke-test.sh" >"$tmp/output" 2>&1 || status=$?
[[ "$status" != 0 && "$status" != 2 && -f "$SMOKE_GUARD_MARKER" ]]
grep -Fxq -- "--disable" "$SMOKE_GUARD_MARKER"
grep -Fxq -- "--noproxy" "$SMOKE_GUARD_MARKER"
grep -Fxq -- "*" "$SMOKE_GUARD_MARKER"
grep -Fxq -- "http://127.0.0.1:3004/api/health" "$SMOKE_GUARD_MARKER"
echo "PASS six unsafe/invalid targets rejected and disposable loopback accepted without a proxy."
