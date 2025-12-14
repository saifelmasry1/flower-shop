#!/usr/bin/env bash
set -euo pipefail
# From Bastion:
kubectl -n monitoring port-forward svc/kps-kube-prometheus-stack-prometheus 9090:9090
