#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
K8S_DIR="$SCRIPT_DIR/../kubernetes"
CLUSTER_NAME="muchtodo"

if ! kind get clusters 2>/dev/null | grep -q "^${CLUSTER_NAME}$"; then
  echo "Creating Kind cluster '${CLUSTER_NAME}'..."
  kind create cluster --name "${CLUSTER_NAME}" --config "$K8S_DIR/kind-config.yaml"
else
  echo "Kind cluster '${CLUSTER_NAME}' already exists. Skipping creation."
fi

echo "Installing NGINX ingress controller..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

echo "Waiting for NGINX ingress controller to be ready..."
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx

echo "Cluster setup complete. Run 'bash scripts/k8s-deploy.sh' to deploy the application."
