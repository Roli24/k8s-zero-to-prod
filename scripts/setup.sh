#!/usr/bin/env bash
# Creates the kind cluster, builds the image, loads it into the cluster, creates the namespace.
set -euo pipefail

CLUSTER="${CLUSTER:-roli-lab}"
IMAGE="learnwithroli/orders-api:1.0"

for tool in docker kind kubectl; do
  command -v "$tool" >/dev/null || { echo "Missing tool: $tool"; exit 1; }
done

if ! kind get clusters | grep -qx "$CLUSTER"; then
  echo ">> Creating cluster $CLUSTER"
  kind create cluster --name "$CLUSTER"
else
  echo ">> Cluster $CLUSTER already exists"
fi

echo ">> Building image $IMAGE"
docker build -t "$IMAGE" .

echo ">> Loading image into kind"
kind load docker-image "$IMAGE" --name "$CLUSTER"

echo ">> Creating namespace"
kubectl apply -f k8s/00-namespace.yaml
kubectl config set-context --current --namespace=orders

echo ">> Ready. Nodes:"
kubectl get nodes
