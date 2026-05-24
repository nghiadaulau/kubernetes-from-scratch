#!/usr/bin/env bash
# Lệnh hands-on bài: Label, selector, namespace và annotation
# Bài viết: https://kkloudtarus.net/blog/labels-selectors-namespaces-annotations
set -euo pipefail

kubectl get pods --show-labels

kubectl get pods -l env=prod          # bằng
kubectl get pods -l 'tier!=frontend'  # khác

kubectl get pods -l 'env=prod,tier=frontend'

kubectl get pods -l 'env in (prod,qa)'      # giá trị nằm trong tập
kubectl get pods -l 'tier notin (frontend)' # giá trị ngoài tập (+ pod không có nhãn)
kubectl get pods -l 'tier'                  # tồn tại nhãn tier (không xét giá trị)
kubectl get pods -l '!tier'                 # KHÔNG tồn tại nhãn tier

kubectl get pod web-prod -o jsonpath='{.metadata.annotations}'

kubectl get pods -l 'kkloud.io/owner'

kubectl create namespace shop
# tạo pod tên web-prod TRONG namespace shop (đã có web-prod ở default)
kubectl get pods -A --field-selector metadata.name=web-prod

kubectl get pods --field-selector 'status.phase=Running,spec.nodeName=worker-0'
kubectl get pods -o wide   # để đối chiếu nodeName

kubectl delete pod web-prod web-dev api-prod cache --now
kubectl delete namespace shop      # xóa namespace dọn sạch mọi thứ bên trong
