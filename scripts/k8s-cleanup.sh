#!/bin/bash
set -euo pipefail

CLUSTER_NAME="muchtodo"

echo "Deleting all resources in muchtodo namespace..."
kubectl delete namespace muchtodo --ignore-not-found

echo "Deleting PersistentVolume (cluster-scoped)..."
kubectl delete pv mongodb-pv --ignore-not-found

echo "Removing NGINX ingress controller..."
kubectl delete namespace ingress-nginx --ignore-not-found

echo "Deleting Kind cluster '${CLUSTER_NAME}'..."
kind delete cluster --name "${CLUSTER_NAME}"

echo "Cleanup complete."
