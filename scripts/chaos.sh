#!/usr/bin/env bash
# Deletes every orders-api pod at once. Run scripts/traffic.sh in another terminal first.
set -euo pipefail

echo ">> Deleting all orders-api pods"
kubectl -n orders delete pod -l app=orders-api --wait=false
kubectl -n orders get pods -l app=orders-api -w
