#!/usr/bin/env bash
# Lệnh hands-on bài: Device Plugin và Extended Resources
# Bài viết: https://kkloudtarus.net/blog/device-plugins
set -euo pipefail

ssh worker-0 'sudo ls /var/lib/kubelet/device-plugins/'

kubectl -n dp-demo logs sample-dp

ssh worker-0 'sudo ls /var/lib/kubelet/device-plugins/ | grep -v kubelet'
kubectl get node worker-0 -o json | jq '.status.capacity["example.com/resource"]'

# pod limits {example.com/resource: "1"}, ghim worker-0
kubectl -n dp-demo logs sample-dp | grep Allocate

kubectl patch node worker-0 --subresource=status --type=json \
  -p='[{"op":"add","path":"/status/capacity/kkloud.io~1widget","value":"2"}]'
kubectl get node worker-0 -o json | jq '.status.capacity["kkloud.io/widget"], .status.allocatable["kkloud.io/widget"]'

# w-one: limits {kkloud.io/widget: "1"} ; w-two: limits {kkloud.io/widget: "2"}
kubectl -n dev-demo get pods -o wide

kubectl -n dev-demo get event --field-selector involvedObject.name=w-two | grep FailedScheduling

kubectl delete namespace dp-demo dev-demo
# gỡ extended resource ảo + dọn entry plugin để lại (kubelet không tự xóa resource nó thôi quản)
kubectl patch node worker-0 --subresource=status --type=json \
  -p='[{"op":"remove","path":"/status/capacity/kkloud.io~1widget"}]'
kubectl patch node worker-0 --subresource=status --type=json \
  -p='[{"op":"remove","path":"/status/capacity/example.com~1resource"},
       {"op":"remove","path":"/status/allocatable/example.com~1resource"}]'
