#!/usr/bin/env bash
# Lệnh hands-on bài: API Aggregation: Gắn API Server Thứ Hai
# Bài viết: https://kkloudtarus.net/blog/api-aggregation
set -euo pipefail

kubectl get apiservice v1beta1.metrics.k8s.io
kubectl get apiservice v1beta1.metrics.k8s.io \
  -o jsonpath='group={.spec.group} version={.spec.version} service={.spec.service.namespace}/{.spec.service.name} available={.status.conditions[0].status}'

kubectl get apiservice | grep -E "Local|metrics" | head

ssh controller-0 'grep -oE "\-\-(requestheader-[a-z-]*|proxy-client-[a-z-]*|enable-aggregator-routing)[^ ]*" \
  /etc/systemd/system/kube-apiserver.service | sort -u'

kubectl get --raw /apis/metrics.k8s.io/v1beta1/nodes

sudo etcdctl ... get /registry/ --prefix --keys-only | grep metrics.k8s.io
