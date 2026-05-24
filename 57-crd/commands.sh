#!/usr/bin/env bash
# Lệnh hands-on bài: CustomResourceDefinition: Thêm Kiểu Của Riêng Bạn
# Bài viết: https://kkloudtarus.net/blog/customresourcedefinition
set -euo pipefail

kubectl apply -f widget-crd.yaml
kubectl api-resources --api-group=kkloud.io

ssh controller-0 'sudo systemctl show kube-apiserver -p ActiveEnterTimestamp --value'
kubectl get --raw /apis/kkloud.io   # trước khi tạo CRD
# ...apply CRD...
kubectl get --raw /apis/kkloud.io/v1
ssh controller-0 'sudo systemctl show kube-apiserver -p ActiveEnterTimestamp --value'

kubectl -n crd-demo apply -f - <<'EOF'
apiVersion: kkloud.io/v1
kind: Widget
metadata: {name: w1}
spec: {size: 3, color: blue}
EOF

# size: 9 (> maximum 5)
# color: purple (ngoài enum red/green/blue)

kubectl -n crd-demo get wg

kubectl -n crd-demo patch widget w1 --subresource=status --type=merge -p '{"status":{"phase":"Ready"}}'
kubectl -n crd-demo get wg w1

sudo etcdctl ... get /registry/kkloud.io/widgets/crd-demo/w1 --keys-only

kubectl delete crd widgets.kkloud.io      # xóa CRD cuốn theo mọi Widget
kubectl delete namespace crd-demo
