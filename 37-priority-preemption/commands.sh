#!/usr/bin/env bash
# Lệnh hands-on bài: Priority và preemption
# Bài viết: https://kkloudtarus.net/blog/priority-va-preemption
set -euo pipefail

kubectl get pod low-1 -o jsonpath='{.spec.priority}'
# 100

kubectl get pods -l tier=low -o wide

kubectl get pods -l 'tier in (low,high)' -o wide
kubectl get pod important -o jsonpath='nominatedNodeName={.status.nominatedNodeName}'

kubectl get events --field-selector involvedObject.name=low-2 | grep Preempted

kubectl get pods -l 'tier in (low,high)' -o wide
kubectl get pod important -o jsonpath='nodeName={.spec.nodeName} priority={.spec.priority}'

kubectl delete pod important low-1 --now
kubectl delete priorityclass low-prio high-prio
