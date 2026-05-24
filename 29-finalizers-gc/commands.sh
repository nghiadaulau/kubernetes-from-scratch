#!/usr/bin/env bash
# Lệnh hands-on bài: Finalizer, ownerReferences và garbage collection
# Bài viết: https://kkloudtarus.net/blog/finalizers-owners-garbage-collection
set -euo pipefail

POD=$(kubectl get pods -l app=rs-demo -o jsonpath='{.items[0].metadata.name}')
kubectl get pod $POD -o jsonpath='owner.kind={.metadata.ownerReferences[0].kind} owner.name={.metadata.ownerReferences[0].name} controller={.metadata.ownerReferences[0].controller} blockOwnerDeletion={.metadata.ownerReferences[0].blockOwnerDeletion}{"\n"}'

kubectl delete rs rs-demo          # cascade mặc định = background
kubectl get pods -l app=rs-demo

kubectl delete rs rs-orphan --cascade=orphan
kubectl get pods -l app=rs-orphan
kubectl get pod <pod> -o jsonpath='{.metadata.ownerReferences}'

kubectl delete configmap cm-final
kubectl get configmap cm-final -o jsonpath='deletionTimestamp={.metadata.deletionTimestamp} finalizers={.metadata.finalizers}{"\n"}'

kubectl patch configmap cm-final --type=json -p='[{"op":"remove","path":"/metadata/finalizers"}]'
kubectl get configmap cm-final

kubectl delete pod -l app=rs-orphan --now   # pod mồ côi phải xóa tay
# cm-final đã xóa; rs-demo + pod đã GC
