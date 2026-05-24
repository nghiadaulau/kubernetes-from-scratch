#!/usr/bin/env bash
# Lệnh hands-on bài: Metrics Server và HorizontalPodAutoscaler
# Bài viết: https://kkloudtarus.net/blog/metrics-server-va-hpa
set -euo pipefail

curl -fsSL https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml \
  -o metrics-server.yaml
# kubelet của ta dùng cert tự ký (Bài 11), metrics-server cần bỏ qua verify:
#   thêm "- --kubelet-insecure-tls" vào args của Deployment
kubectl apply -f metrics-server.yaml

kubectl get apiservice v1beta1.metrics.k8s.io -o jsonpath='{.status.conditions[?(@.type=="Available")].message}'

ssh controller-0 'ping -c2 10.200.0.55'      # pod IP của metrics-server
# 0% packet loss

# thêm vào ExecStart của kube-apiserver trên CẢ 3 controller, rồi restart:
#   --enable-aggregator-routing=true

kubectl get apiservice v1beta1.metrics.k8s.io -o jsonpath='{.status.conditions[?(@.type=="Available")].status}'
# True
kubectl top nodes

# Deployment cpu-app: 1 replica, container requests cpu 100m, chạy sleep
kubectl autoscale deployment cpu-app --cpu-percent=50 --min=1 --max=4
kubectl get hpa cpu-app

POD=$(kubectl get pods -l app=cpu-app -o jsonpath='{.items[0].metadata.name}')
kubectl exec $POD -- sh -c 'yes > /dev/null &'
# theo dõi:
kubectl get hpa cpu-app -w

kubectl get events --field-selector involvedObject.name=cpu-app,reason=SuccessfulRescale

kubectl delete hpa cpu-app
kubectl delete deployment cpu-app --now
