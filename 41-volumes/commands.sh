#!/usr/bin/env bash
# Lệnh hands-on bài: Volume: ephemeral, hostPath và projected
# Bài viết: https://kkloudtarus.net/blog/volumes-ephemeral-projected
set -euo pipefail

kubectl exec shared-vol -c reader -- cat /shared/now.txt

ssh worker-0 'echo "toi-la-file-tren-host-worker-0" | sudo tee /var/k8s-demo/marker.txt'

kubectl exec host-vol -- cat /host-data/marker.txt

kubectl exec projected-vol -- sh -c '
  echo "configMap:   $(cat /projected/cm/app.conf)"
  echo "secret:      $(cat /projected/sec/db.pass)"
  echo "downwardAPI: $(cat /projected/meta/labels)"
  echo "saToken:     $(cut -c1-25 /projected/token/sa.jwt)..."'

kubectl delete pod shared-vol host-vol projected-vol --now
kubectl delete configmap proj-cm ; kubectl delete secret proj-sec
ssh worker-0 'sudo rm -rf /var/k8s-demo'      # xóa marker trên host
