#!/usr/bin/env bash
# Lệnh hands-on bài: Vòng Đời Một Request: Từ kubectl apply Tới Pod Chạy
# Bài viết: https://kkloudtarus.net/blog/vong-doi-mot-request
set -euo pipefail

kubectl get --raw /api/v1/namespaces/default/pods/trace-845c78d578-vf8zg -v=8

# Pod thuộc về ReplicaSet nào, ReplicaSet thuộc Deployment nào
kubectl get pod trace-845c78d578-vf8zg -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}'
kubectl get rs trace-845c78d578 -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}'

kubectl get pod trace-845c78d578-vf8zg -o jsonpath='nodeName={.spec.nodeName}{"\n"}podIP={.status.podIP}'

kubectl get events --field-selector involvedObject.name=trace-845c78d578-vf8zg
