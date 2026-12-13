#!/usr/bin/env bash
# Deletes the whole kind cluster.
set -euo pipefail

CLUSTER="${CLUSTER:-roli-lab}"
kind delete cluster --name "$CLUSTER"
