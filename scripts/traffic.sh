#!/usr/bin/env bash
# Sends a request every 0.2s from INSIDE the cluster, through the Service.
# Prints: time  status-code  pod-that-answered
# (port-forward pins to one pod and dies with it, so we don't use it for the chaos test.)
set -euo pipefail

kubectl -n orders delete pod traffic --ignore-not-found >/dev/null

kubectl -n orders run traffic --image=curlimages/curl --restart=Never --command -- sh -c '
while true; do
  body=$(curl -s --max-time 1 -w " %{http_code}" http://orders-api:8080/api/whoami || true)
  code=${body##* }
  pod=$(echo "$body" | sed -n "s/.*\"pod\":\"\([^\"]*\)\".*/\1/p")
  [ "$code" = "000" ] && code="DOWN"
  echo "$(date +%H:%M:%S)  $code  ${pod:--}"
  sleep 0.2
done'

kubectl -n orders wait --for=condition=Ready pod/traffic --timeout=60s >/dev/null
kubectl -n orders logs -f traffic
