#!/usr/bin/env bash
# Lệnh hands-on bài: Topology spread, pod overhead và scheduling readiness
# Bài viết: https://kkloudtarus.net/blog/topology-spread-overhead-scheduling-readiness
set -euo pipefail

kubectl get pods -l app=ts -o wide | awk '{print $7}' | sort | uniq -c

kubectl get pod oh-pod -o jsonpath='{.spec.overhead}'

kubectl describe node worker-1 | sed -n '/Allocated resources/,/Events/p' | grep -iE 'cpu|memory'

kubectl get pod gated -o wide
kubectl get pod gated -o jsonpath='{.spec.schedulingGates}'

kubectl patch pod gated --type=json -p='[{"op":"remove","path":"/spec/schedulingGates"}]'
kubectl get pod gated -o wide

kubectl delete deployment ts
kubectl delete pod gated oh-pod --now
kubectl delete runtimeclass overhead-demo
