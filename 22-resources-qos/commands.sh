#!/usr/bin/env bash
# Lệnh hands-on bài: Requests, limits, QoS và Downward API
# Bài viết: https://kkloudtarus.net/blog/requests-limits-qos-downward-api
set -euo pipefail

for p in qos-guaranteed qos-burstable qos-besteffort; do
  echo "$p => $(kubectl get pod $p -o jsonpath='{.status.qosClass}')"
done

kubectl get pod oom-demo
kubectl get pod oom-demo -o jsonpath='phase={.status.phase}{"\n"}reason={.status.containerStatuses[0].state.terminated.reason} exitCode={.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'

kubectl exec downward-demo -- sh -c 'env | grep ^MY_ | sort'
kubectl exec downward-demo -- cat /etc/podinfo/labels

kubectl get pod downward-demo -o jsonpath='nodeName={.spec.nodeName} podIP={.status.podIP}{"\n"}'

kubectl delete pod qos-guaranteed qos-burstable qos-besteffort downward-demo oom-demo --now
