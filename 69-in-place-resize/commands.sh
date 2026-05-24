#!/usr/bin/env bash
# Lệnh hands-on bài: In-place Pod Resize
# Bài viết: https://kkloudtarus.net/blog/in-place-pod-resize
set -euo pipefail

ssh worker-0 'D=$(find /sys/fs/cgroup/kubepods.slice -type d -name "*pod<uid>*")
  cat $D/cpu.max; cat $D/memory.max'

kubectl -n resize-demo patch pod rz --subresource resize --patch \
  '{"spec":{"containers":[{"name":"c","resources":{"requests":{"cpu":"250m","memory":"128Mi"},"limits":{"cpu":"500m","memory":"256Mi"}}}]}}'

ssh worker-0 'cat $D/cpu.max; cat $D/memory.max'
kubectl -n resize-demo get pod rz -o jsonpath='restarts={.status.containerStatuses[0].restartCount} allocated={.status.containerStatuses[0].resources.limits}'

kubectl -n resize-demo patch pod rz --subresource resize --patch \
  '{"spec":{"containers":[{"name":"c","resources":{"requests":{"cpu":"500m","memory":"256Mi"},"limits":{"cpu":"500m","memory":"256Mi"}}}]}}'

kubectl delete namespace resize-demo
