#!/usr/bin/env bash
# Lệnh hands-on bài: StatefulSet: danh tính ổn định và thứ tự
# Bài viết: https://kkloudtarus.net/blog/statefulset
set -euo pipefail

for p in web-0 web-1 web-2; do echo "$p -> hostname: $(kubectl exec $p -- hostname)"; done

kubectl exec web-0 -- nslookup web-1.web.default.svc.cluster.local

kubectl exec web-0 -- nslookup web.default.svc.cluster.local
kubectl get svc web -o jsonpath='clusterIP={.spec.clusterIP}{"\n"}'

for i in $(seq 1 12); do
  echo "t=$i: $(kubectl get pods -l app=web --no-headers | awk '{print $1"="$3}' | tr '\n' ' ')"
  sleep 2
done

kubectl delete pod web-1 --now
# poll:
t=1: web-0=Running web-1=ContainerCreating web-2=Running
t=2: web-0=Running web-1=Running       web-2=Running

kubectl scale statefulset/web --replicas=2
# poll:
t=1: web-0=Running web-1=Running web-2=Terminating

kubectl delete statefulset web
kubectl delete svc web
