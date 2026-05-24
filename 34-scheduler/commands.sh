#!/usr/bin/env bash
# Lệnh hands-on bài: Scheduler và scheduling framework
# Bài viết: https://kkloudtarus.net/blog/scheduler-va-scheduling-framework
set -euo pipefail

kubectl get pod too-greedy -o wide
kubectl get event --field-selector involvedObject.name=too-greedy | grep FailedScheduling

kubectl get pod fits-fine -o wide
kubectl get event --field-selector involvedObject.name=fits-fine,reason=Scheduled

kubectl get pod fits-fine -o jsonpath='{.spec.schedulerName}{"\n"}'
kubectl get lease kube-scheduler -n kube-system -o jsonpath='{.spec.holderIdentity}{"\n"}'

# tạo spread-1..4, mỗi pod requests cpu: 50m
kubectl get pods -l app=spread -o wide

kubectl describe node worker-0 | grep -A2 "Allocated resources" | grep cpu   # 300m
kubectl describe node worker-1 | grep -A2 "Allocated resources" | grep cpu   # 1100m

kubectl delete pod too-greedy fits-fine --now
kubectl delete pod -l app=spread --now
