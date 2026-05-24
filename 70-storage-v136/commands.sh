#!/usr/bin/env bash
# Lệnh hands-on bài: Storage Mới của v1.36
# Bài viết: https://kkloudtarus.net/blog/storage-moi-v136
set -euo pipefail

kubectl -n stor-demo exec oci-vol -- ls /oci

kubectl -n stor-demo patch pvc vac-pvc --type=merge \
  -p '{"spec":{"volumeAttributesClassName":"ebs-gold"}}'

# poll PVC + describe EBS volume thật

kubectl get crd | grep groupsnapshot

kubectl delete namespace stor-demo
kubectl delete volumeattributesclass ebs-silver ebs-gold
