#!/usr/bin/env bash
# Lệnh hands-on bài: Metrics, Traces và API Priority and Fairness
# Bài viết: https://kkloudtarus.net/blog/metrics-traces-apf
set -euo pipefail

kubectl get --raw /metrics | grep -E "apiserver_current_inflight_requests|apiserver_request_total" | head

kubectl get --raw /api/v1/nodes/worker-0/proxy/metrics | grep kubelet_running_containers

kubectl get prioritylevelconfigurations

kubectl get flowschemas

kubectl get --raw /debug/api_priority_and_fairness/dump_priority_levels

ssh controller-0 'grep -c tracing-config-file /etc/systemd/system/kube-apiserver.service'
