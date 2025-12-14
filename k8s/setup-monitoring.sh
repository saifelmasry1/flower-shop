#!/usr/bin/env bash
set -euo pipefail

# Run this from the Bastion host (or Jenkins on the Bastion), because the EKS endpoint is PRIVATE.

NAMESPACE="monitoring"
RELEASE_NAME="kps"

echo "==> Creating namespace (idempotent)"
kubectl create ns "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

echo "==> Adding Helm repo (idempotent)"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update >/dev/null

echo "==> Installing/Upgrading kube-prometheus-stack"
helm upgrade --install "${RELEASE_NAME}" prometheus-community/kube-prometheus-stack \
  -n "${NAMESPACE}" \
  -f "k8s/monitoring/kube-prometheus-stack-values.yaml"

echo "==> Applying ServiceMonitor for the backend"
kubectl apply -f "k8s/monitoring/servicemonitor-backend.yaml"

echo
echo "Done ✅"
echo
echo "To open Grafana from your laptop using the Bastion tunnel:"
echo "  1) SSH to Bastion"
echo "  2) Run: kubectl -n monitoring port-forward svc/${RELEASE_NAME}-grafana 3000:80"
echo "  3) Get admin password: kubectl -n monitoring get secret ${RELEASE_NAME}-grafana -o jsonpath=\"{.data.admin-password}\" | base64 -d; echo"
echo "  4) Open: http://localhost:3000  (user: admin)"
