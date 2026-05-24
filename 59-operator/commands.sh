#!/usr/bin/env bash
# Lệnh hands-on bài: Operator: CRD Cộng Vòng Lặp Reconcile
# Bài viết: https://kkloudtarus.net/blog/operator-pattern
set -euo pipefail

kubectl -n op-demo apply -f - <<'EOF'
apiVersion: kkloud.io/v1
kind: Echo
metadata: {name: hello}
spec: {message: "xin chao operator", replicas: 2}
EOF
# chờ ~10s
kubectl -n op-demo get ec
kubectl -n op-demo get deploy echo-hello

kubectl -n op-demo get deploy echo-hello \
  -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name} controller={.metadata.ownerReferences[0].controller}'

kubectl -n op-demo patch echo hello --type=merge -p '{"spec":{"replicas":4}}'
# chờ vòng reconcile kế
kubectl -n op-demo get deploy echo-hello

kubectl -n op-demo delete echo hello
kubectl -n op-demo get deploy echo-hello

kubectl delete crd echoes.kkloud.io      # xóa CRD + mọi Echo còn lại
kubectl delete namespace op-demo          # xóa operator, SA, RBAC
