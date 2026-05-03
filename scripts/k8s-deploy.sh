#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
K8S_DIR="$SCRIPT_DIR/../kubernetes"
CLUSTER_NAME="muchtodo"

if ! kind get clusters 2>/dev/null | grep -q "^${CLUSTER_NAME}$"; then
  echo "No cluster found. Run 'bash scripts/cluster-setup.sh' first."
  exit 1
fi

echo "Building Docker image..."
bash "$SCRIPT_DIR/docker-build.sh"

echo "Loading image into Kind cluster..."
kind load docker-image muchtodo-api:latest --name "${CLUSTER_NAME}"

echo "Applying namespace..."
kubectl apply -f "$K8S_DIR/namespace.yaml"

echo "Setting up MongoDB storage..."
kubectl apply -f "$K8S_DIR/mongodb/mongodb-pvc.yaml"

echo "Deploying MongoDB..."
kubectl apply -f "$K8S_DIR/mongodb/mongodb-configmap.yaml"
kubectl apply -f "$K8S_DIR/mongodb/mongodb-secret.yaml"
kubectl apply -f "$K8S_DIR/mongodb/mongodb-deployment.yaml"
kubectl apply -f "$K8S_DIR/mongodb/mongodb-service.yaml"

echo "Waiting for MongoDB to be ready..."
kubectl rollout status deployment/mongodb-deployment -n muchtodo
echo "Deploying backend application..."
kubectl apply -f "$K8S_DIR/backend/backend-configmap.yaml"
kubectl apply -f "$K8S_DIR/backend/backend-secret.yaml"
kubectl apply -f "$K8S_DIR/backend/backend-deployment.yaml"
kubectl apply -f "$K8S_DIR/backend/backend-service.yaml"

echo "Waiting for backend to be ready..."
kubectl rollout status deployment/backend-deployment -n muchtodo
echo "Applying ingress..."
kubectl apply -f "$K8S_DIR/ingress.yaml"

echo "All resources applied successfully."
kubectl get all -n muchtodo
kubectl get ingress -n muchtodo
