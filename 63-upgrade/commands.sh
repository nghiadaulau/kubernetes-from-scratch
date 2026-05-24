#!/usr/bin/env bash
# Lệnh hands-on bài: Nâng Cấp và Version Skew
# Bài viết: https://kkloudtarus.net/blog/upgrade-va-version-skew
set -euo pipefail

kubectl version | head -3
kubectl get nodes -o wide | awk '{print $1, $5}'

kubectl drain worker-0 --ignore-daemonsets --delete-emptydir-data --force

kubectl get nodes

kubectl uncordon worker-0
kubectl get nodes
