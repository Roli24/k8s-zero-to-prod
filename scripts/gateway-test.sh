#!/usr/bin/env bash
# Calls both apps through the ONE Gateway, choosing the app by hostname.
# Usage: ./scripts/gateway-test.sh [number-of-calls]
set -euo pipefail

N="${1:-4}"
NS=orders
GW=roli-gateway

ADDR="$(kubectl -n "$NS" get gateway "$GW" -o jsonpath='{.status.addresses[0].value}' 2>/dev/null || true)"
TARGET=""
CLEANUP=""

if [ -n "$ADDR" ] && curl -s --max-time 2 -o /dev/null "http://${ADDR}/" ; then
  TARGET="http://${ADDR}"
  echo ">> Gateway address: ${ADDR}"
else
  # Fallback (common on macOS/Windows): port-forward the Service behind the Gateway.
  SVC="$(kubectl get svc -A --no-headers | awk -v g="$GW" '$2 ~ g {print $1"/"$2; exit}')"
  if [ -z "$SVC" ]; then
    echo "No reachable Gateway address and no Service for ${GW}. Check: kubectl -n ${NS} describe gateway ${GW}"
    exit 1
  fi
  echo ">> Gateway IP not reachable from this machine, port-forwarding ${SVC} to localhost:8088"
  kubectl -n "${SVC%%/*}" port-forward "svc/${SVC##*/}" 8088:80 >/dev/null 2>&1 &
  CLEANUP=$!
  sleep 2
  TARGET="http://127.0.0.1:8088"
fi

for host in orders.roli.local payments.roli.local; do
  echo
  echo ">> Host: ${host}"
  for _ in $(seq 1 "$N"); do
    curl -s -H "Host: ${host}" "${TARGET}/api/whoami"; echo
  done
done

echo
echo ">> Unknown host (no route matches):"
curl -s -o /dev/null -w "HTTP %{http_code}\n" -H "Host: nope.roli.local" "${TARGET}/api/whoami"

[ -n "$CLEANUP" ] && kill "$CLEANUP" 2>/dev/null || true
