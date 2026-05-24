#!/usr/bin/env bash
# Lệnh hands-on bài: NetworkPolicy: Tường Lửa Theo Nhãn
# Bài viết: https://kkloudtarus.net/blog/networkpolicy
set -euo pipefail

kubectl create namespace np-demo
kubectl -n np-demo run web --image=registry.k8s.io/e2e-test-images/agnhost:2.45 \
  --labels="app=web" --port=8080 -- netexec --http-port=8080
kubectl -n np-demo run frontend --image=busybox:1.36 --labels="role=frontend" -- sleep 100000
kubectl -n np-demo run other    --image=busybox:1.36 --labels="role=other"    -- sleep 100000
kubectl -n np-demo get pods -o wide

kubectl -n np-demo exec frontend -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname
kubectl -n np-demo exec other    -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname

kubectl -n np-demo apply -f web-deny-ingress.yaml
kubectl -n np-demo exec frontend -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname
kubectl -n np-demo exec other    -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname

kubectl -n np-demo apply -f web-allow-frontend.yaml
kubectl -n np-demo exec frontend -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname
kubectl -n np-demo exec other    -- wget -qO- --timeout=4 http://10.200.0.141:8080/hostname
kubectl -n np-demo get netpol

CIL=$(kubectl -n kube-system get pod -l k8s-app=cilium \
  --field-selector spec.nodeName=worker-0 -o jsonpath='{.items[0].metadata.name}')
kubectl -n kube-system exec $CIL -c cilium-agent -- hubble observe --to-pod np-demo/web --last 12 -o compact

kubectl -n kube-system exec $CIL -c cilium-agent -- cilium-dbg identity get 26159 | grep role
kubectl -n kube-system exec $CIL -c cilium-agent -- cilium-dbg identity get 46753 | grep role

kubectl delete namespace np-demo
