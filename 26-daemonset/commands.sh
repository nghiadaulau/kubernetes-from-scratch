#!/usr/bin/env bash
# Lệnh hands-on bài: DaemonSet: một pod trên mỗi node
# Bài viết: https://kkloudtarus.net/blog/daemonset
set -euo pipefail

kubectl get nodes
kubectl get ds node-agent
kubectl get pods -l app=node-agent -o wide

POD=$(kubectl get pods -l app=node-agent -o jsonpath='{.items[0].metadata.name}')
kubectl get pod $POD -o jsonpath='{.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms}{"\n"}'

kubectl get pod $POD -o jsonpath='{range .spec.tolerations[*]}{.key} {.operator} {.effect}{"\n"}{end}'

kubectl label node worker-0 disk=ssd

kubectl get ds ssd-agent
kubectl get pods -l app=ssd-agent -o wide

kubectl get ds node-agent -o jsonpath='{.spec.updateStrategy.type}{"\n"}'
# RollingUpdate

kubectl delete ds node-agent ssd-agent
kubectl label node worker-0 disk-      # gỡ nhãn đã gắn
