#!/usr/bin/env bash
# Lệnh hands-on bài: Affinity, taint và toleration
# Bài viết: https://kkloudtarus.net/blog/affinity-taints-tolerations
set -euo pipefail

kubectl label node worker-0 disktype=ssd
kubectl label node worker-1 disktype=hdd

kubectl get pods aff-ssd aff-nvme -o wide

kubectl get pods -l app=spread-aa -o wide

kubectl taint nodes worker-1 dedicated=team-a:NoSchedule

kubectl get pods no-tol with-tol -o wide

kubectl taint nodes worker-1 evict=now:NoExecute
kubectl get pod with-tol -o wide

kubectl taint nodes worker-1 evict:NoExecute-          # gỡ taint (dấu - cuối)
kubectl taint nodes worker-1 dedicated:NoSchedule-
kubectl label node worker-0 disktype- ; kubectl label node worker-1 disktype-
kubectl delete pod no-tol with-tol --now
kubectl delete deployment spread-aa
