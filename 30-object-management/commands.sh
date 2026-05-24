#!/usr/bin/env bash
# Lệnh hands-on bài: Quản lý object, nhãn khuyến nghị và storage version
# Bài viết: https://kkloudtarus.net/blog/object-management-labels-storage-versions
set -euo pipefail

kubectl create deployment imp-cmd --image=busybox:1.36 -- sleep 3600

kubectl create -f cm.yaml      # cm.yaml định nghĩa ConfigMap imp-obj
kubectl create -f cm.yaml      # chạy LẦN NỮA

kubectl apply -f dep.yaml          # tạo Deployment decl-app (replicas: 2)
# ... sửa replicas 2 -> 3 trong file ...
kubectl diff -f dep.yaml

kubectl apply -f dep.yaml           # apply LẦN NỮA

kubectl get deploy -l app.kubernetes.io/part-of=wordpress
kubectl get deploy -l 'app.kubernetes.io/component in (database)'

kubectl api-versions | grep -E "autoscaling|networking"

sudo etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/etcd/etcd-ca.pem --cert=/etc/etcd/etcd.pem --key=/etc/etcd/etcd-key.pem \
  get /registry/deployments/default/decl-app | head -c 80 | tr -c '[:print:]' '.'

kubectl delete deployment imp-cmd decl-app recommended
kubectl delete cm imp-obj
