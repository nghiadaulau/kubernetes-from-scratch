#!/usr/bin/env bash
# Lệnh hands-on bài: Leader Election, Addon và Node Autoscaling
# Bài viết: https://kkloudtarus.net/blog/leader-election-addons-node-autoscaling
set -euo pipefail

kubectl -n kube-system get lease kube-controller-manager kube-scheduler

ssh controller-0 'sudo systemctl stop kube-controller-manager'
# chờ lease hết hạn + bầu lại (~15s)
kubectl -n kube-system get lease kube-controller-manager -o jsonpath='{.spec.holderIdentity}'

ssh controller-0 'sudo systemctl start kube-controller-manager'
