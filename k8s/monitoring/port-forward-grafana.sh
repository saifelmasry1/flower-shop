#!/usr/bin/env bash
set -euo pipefail
# From Bastion:
kubectl -n monitoring port-forward svc/kps-grafana 3000:80
