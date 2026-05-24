#!/usr/bin/env bash
# Lệnh hands-on bài: Node-pressure eviction
# Bài viết: https://kkloudtarus.net/blog/node-pressure-eviction
set -euo pipefail

ssh worker-0 'printf "evictionHard:\n  memory.available: \"2500Mi\"\n" | sudo tee -a /var/lib/kubelet/kubelet-config.yaml
  sudo systemctl restart kubelet'
kubectl get node worker-0 -o jsonpath='MemoryPressure={..conditions[?(@.type=="MemoryPressure")].status}'
# MemoryPressure=False   (3390Mi > 2500Mi, chưa áp lực)

kubectl get pod memhog -o jsonpath='{.status.message}'

kubectl get pods -n kube-system -o wide | grep coredns

ssh worker-0 'sudo mv /var/lib/kubelet/kubelet-config.yaml.bak /var/lib/kubelet/kubelet-config.yaml && sudo systemctl restart kubelet'
kubectl delete pod memhog --now
