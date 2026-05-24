#!/usr/bin/env bash
# Lệnh hands-on bài: Probe: liveness, readiness và startup
# Bài viết: https://kkloudtarus.net/blog/probes-liveness-readiness-startup
set -euo pipefail

kubectl get pod liveness-exec
kubectl get pod liveness-exec -o jsonpath='restartCount={.status.containerStatuses[0].restartCount}{"\n"}lastState={.status.containerStatuses[0].lastState.terminated.reason} exitCode={.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'

kubectl events --for pod/liveness-exec

kubectl get pod ready-demo
kubectl get pod ready-demo -o jsonpath='Ready={..conditions[?(@.type=="Ready")].status} ContainersReady={..conditions[?(@.type=="ContainersReady")].status}{"\n"}'
kubectl get endpointslices -l kubernetes.io/service-name=ready-demo \
  -o jsonpath='{range .items[*]}endpoints={.endpoints[*].addresses} ready={.endpoints[*].conditions.ready}{"\n"}{end}'
kubectl get endpoints ready-demo

kubectl exec ready-demo -- touch /tmp/ready
sleep 6
kubectl get pod ready-demo
kubectl get endpointslices -l kubernetes.io/service-name=ready-demo \
  -o jsonpath='{range .items[*]}endpoints={.endpoints[*].addresses} ready={.endpoints[*].conditions.ready}{"\n"}{end}'
kubectl get endpoints ready-demo

kubectl get pod startup-demo
kubectl get pod startup-demo -o jsonpath='restartCount={.status.containerStatuses[0].restartCount} started={.status.containerStatuses[0].started}{"\n"}'
kubectl events --for pod/startup-demo

kubectl delete pod liveness-exec ready-demo startup-demo --now
kubectl delete svc ready-demo
