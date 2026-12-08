#!/bin/bash
# image/gate.mjs runs before Factory. With an allowlist it exits 0 at once so the CMD
# execs Factory unchanged. Without one it must stay up as a locked setup page, not crash:
# a crash loop marks the deploy failed and drags the template's health score down.
#   test/gate_test.sh   (needs only node and curl)
set -uo pipefail
cd "$(dirname "$0")/.."
GATE=image/gate.mjs PORT=14112
fail=0
ok() { echo "ok   $1"; }
no() { echo "FAIL $1"; fail=1; }

# 1. Allowlist present: hand over to Factory immediately.
FACTORY_ALLOWED_EMAILS=' Owner@Example.com ' PORT=$PORT node "$GATE" & pid=$!
for _ in $(seq 1 50); do kill -0 $pid 2>/dev/null || break; sleep 0.1; done
if kill -0 $pid 2>/dev/null; then no "still running with an allowlist"; kill $pid; wait $pid 2>/dev/null
elif wait $pid; then ok "exits 0 with an allowlist"; else no "exited non-zero with an allowlist"; fi

# 2. Allowlist missing, empty or only separators: locked setup page, never Factory.
for val in unset '' ' , '; do
  if [ "$val" = unset ]; then env -u FACTORY_ALLOWED_EMAILS PORT=$PORT node "$GATE" 2>/dev/null & pid=$!
  else FACTORY_ALLOWED_EMAILS="$val" PORT=$PORT node "$GATE" 2>/dev/null & pid=$!; fi
  up=0; for _ in $(seq 1 50); do curl -fs -o /dev/null "http://127.0.0.1:$PORT/health" && { up=1; break; }
    kill -0 $pid 2>/dev/null || break; sleep 0.1; done
  if [ $up = 1 ]; then
    ok "[$val] stays up, /health 200 on 127.0.0.1"
    curl -fs -o /dev/null -g "http://[::1]:$PORT/health" && ok "[$val] answers on [::1]" || no "[$val] no IPv6 listener"
    body=$(curl -s -H 'Accept: text/html' -w '\n%{http_code}' "http://127.0.0.1:$PORT/")
    [ "${body##*$'\n'}" = 503 ] && [[ "$body" == *FACTORY_ALLOWED_EMAILS* ]] \
      && ok "[$val] / is a 503 setup page naming FACTORY_ALLOWED_EMAILS" || no "[$val] / returned: ${body:0:200}"
    c=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/web/factories")
    [ "$c" = 503 ] && ok "[$val] API locked (503)" || no "[$val] API returned $c"
  else no "[$val] not serving (exited: $(kill -0 $pid 2>/dev/null && echo no || echo yes))"; fi
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
done

exit $fail
