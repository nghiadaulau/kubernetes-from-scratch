#!/usr/bin/env bash
# Lệnh hands-on bài: Node Log Query và Phân Quyền Kubelet Chi Tiết
# Bài viết: https://kkloudtarus.net/blog/node-log-query-va-kubelet-authz
set -euo pipefail

kubectl get --raw /api/v1/nodes/worker-0/proxy/configz | jq '.kubeletconfig.enableSystemLogQuery'

kubectl get --raw "/api/v1/nodes/worker-0/proxy/logs/?query=kubelet&tailLines=3"

kubectl get --raw "/api/v1/nodes/worker-0/proxy/logs/?query=containerd&tailLines=1"

SA=system:serviceaccount:kauthz:metrics-reader
for sr in metrics proxy log healthz configz stats; do
  echo "nodes/$sr: $(kubectl auth can-i get nodes --subresource=$sr --as=$SA)"
done

# revert kubelet worker-0 về cấu hình cũ (bỏ enableSystemLogQuery)
ssh worker-0 'sudo mv /var/lib/kubelet/kubelet-config.yaml.bak /var/lib/kubelet/kubelet-config.yaml; sudo systemctl restart kubelet'
kubectl delete namespace kauthz
kubectl delete clusterrole kubelet-metrics-only
kubectl delete clusterrolebinding kubelet-metrics-only
