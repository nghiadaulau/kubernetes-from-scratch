#!/usr/bin/env bash
# Lệnh hands-on bài: LB IPAM và Traffic Policy
# Bài viết: https://kkloudtarus.net/blog/lb-ipam-va-traffic-policy
set -euo pipefail

kubectl create namespace lb-demo
kubectl -n lb-demo create deployment web --image=hashicorp/http-echo:1.0 -- /http-echo -text=hello-lb -listen=:8080
kubectl -n lb-demo expose deployment web --type=LoadBalancer --port=80 --target-port=8080
kubectl -n lb-demo get svc web

kubectl apply -f demo-pool.yaml
kubectl get ciliumloadbalancerippool
kubectl -n lb-demo get svc web
kubectl -n lb-demo get svc web -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'

kubectl -n lb-demo get gateway gw

# từ worker-1
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://192.0.2.10/

kubectl -n kube-system exec ds/cilium -c cilium-agent -- cilium-dbg service list | grep 192.0.2

# từ lb-0 (10.0.1.10), gọi NodePort của worker-1
curl -s http://10.0.1.21:31888/clientip

kubectl -n lb-demo patch svc echo -p '{"spec":{"externalTrafficPolicy":"Local"}}'

curl -s -m5 -o /dev/null -w "HTTP %{http_code}\n" http://10.0.1.21:31888/clientip   # worker-1: không pod
curl -s http://10.0.1.20:31888/clientip                                            # worker-0: có pod

kubectl delete namespace lb-demo                          # web, echo, gateway gw
kubectl delete ciliumloadbalancerippool demo-pool
