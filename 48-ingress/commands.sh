#!/usr/bin/env bash
# Lệnh hands-on bài: Ingress: Đưa HTTP Từ Ngoài Vào (Bằng Cilium)
# Bài viết: https://kkloudtarus.net/blog/ingress-cilium
set -euo pipefail

helm upgrade cilium cilium/cilium --version 1.19.4 --namespace kube-system --reuse-values \
  --set ingressController.enabled=true \
  --set ingressController.default=true \
  --set ingressController.loadbalancerMode=shared \
  --set ingressController.service.type=NodePort \
  --set ingressController.service.insecureNodePort=32080 \
  --set ingressController.service.secureNodePort=32443

kubectl -n kube-system rollout restart deploy/cilium-operator   # tạo CRD CiliumEnvoyConfig + watch Ingress
kubectl -n kube-system rollout restart ds/cilium                # agent nạp listener Envoy

kubectl get ingressclass
kubectl -n kube-system get svc cilium-ingress

# foo: "Xin chao tu FOO service" ; bar: "Xin chao tu BAR service" — mỗi app 1 Deployment + 1 Service :80
kubectl create namespace ing-demo
# (manifest đầy đủ trong repo: foo/bar Deployment image hashicorp/http-echo + Service ClusterIP 80→8080)
kubectl -n ing-demo get svc

kubectl -n kube-system get cec cilium-ingress          # CiliumEnvoyConfig Cilium tự sinh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- cilium-dbg envoy admin listeners

IP=10.0.1.20                          # IP nội bộ worker-0
curl -s -H "Host: apps.kkloud.local" $IP:32080/foo     # path /foo
curl -s -H "Host: apps.kkloud.local" $IP:32080/bar     # path /bar
curl -s -H "Host: foo.kkloud.local"  $IP:32080/        # host foo
curl -s -H "Host: bar.kkloud.local"  $IP:32080/        # host bar
curl -s -o /dev/null -w "HTTP %{http_code}\n" -H "Host: nope.kkloud.local" $IP:32080/   # host lạ
curl -s -o /dev/null -w "HTTP %{http_code}\n" -H "Host: apps.kkloud.local" $IP:32080/baz # path lạ

kubectl delete namespace ing-demo        # xóa foo, bar, demo-ingress
