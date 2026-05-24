#!/usr/bin/env bash
# Lệnh hands-on bài: GC, cgroup v2, Swap và Tắt Node Có Trật Tự
# Bài viết: https://kkloudtarus.net/blog/gc-cgroup-swap-node-shutdown
set -euo pipefail

ssh worker-0 'stat -fc %T /sys/fs/cgroup'

ssh worker-0 'ls -d /sys/fs/cgroup/kubepods.slice/*/ | xargs -n1 basename'

# pod uid=0905ccf2-..., qos=Burstable
ssh worker-0 'D=$(find /sys/fs/cgroup/kubepods.slice -type d -name "*pod0905ccf2*")
  cat $D/memory.max; cat $D/cpu.max'

kubectl get --raw /api/v1/nodes/worker-0/proxy/configz | jq '.kubeletconfig |
  {imageGCHighThresholdPercent, imageGCLowThresholdPercent, imageMinimumGCAge}'

ssh worker-0 'free -h | grep -i swap'
kubectl get --raw .../configz | jq '.kubeletconfig.failSwapOn'

kubectl get --raw .../configz | jq '.kubeletconfig | {shutdownGracePeriod, shutdownGracePeriodCriticalPods}'

kubectl delete namespace cg-demo
