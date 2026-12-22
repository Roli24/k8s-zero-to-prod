#!/usr/bin/env bash
# Starts cloud-provider-kind: gives kind clusters LoadBalancer IPs AND a Gateway API controller
# (it also installs the Gateway API CRDs and a GatewayClass named "cloud-provider-kind").
# Keep it running while you work. Stop it with: docker stop cloud-provider-kind
set -euo pipefail

if docker ps --format '{{.Names}}' | grep -qx cloud-provider-kind; then
  echo ">> cloud-provider-kind already running"
  exit 0
fi

VERSION="${CPK_VERSION:-$(basename "$(curl -s -L -o /dev/null -w '%{url_effective}' https://github.com/kubernetes-sigs/cloud-provider-kind/releases/latest)")}"
echo ">> Starting cloud-provider-kind ${VERSION}"
docker run -d --name cloud-provider-kind --rm --network host \
  -v /var/run/docker.sock:/var/run/docker.sock \
  "registry.k8s.io/cloud-provider-kind/cloud-controller-manager:${VERSION}"

echo ">> Waiting for the GatewayClass to appear"
for _ in $(seq 1 30); do
  if kubectl get gatewayclass cloud-provider-kind >/dev/null 2>&1; then
    kubectl get gatewayclass
    exit 0
  fi
  sleep 2
done
echo "GatewayClass not found yet. Check: docker logs cloud-provider-kind"
exit 1
