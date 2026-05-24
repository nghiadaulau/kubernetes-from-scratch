#!/usr/bin/env bash
# Lệnh hands-on bài: PersistentVolume và PersistentVolumeClaim
# Bài viết: https://kkloudtarus.net/blog/persistentvolume-va-persistentvolumeclaim
set -euo pipefail

kubectl get pv pv-static

kubectl get pv pv-static  -o jsonpath='PV.status={.status.phase} PV.claimRef={.spec.claimRef.namespace}/{.spec.claimRef.name}{"\n"}'
kubectl get pvc pvc-app   -o jsonpath='PVC.status={.status.phase} PVC.volumeName={.spec.volumeName}{"\n"}'

kubectl exec user-pod  -- sh -c 'echo "du-lieu-ben-vung-001" > /data/file.txt'
kubectl delete pod user-pod --now
# ... tạo user-pod2 dùng cùng pvc-app ...
kubectl exec user-pod2 -- cat /data/file.txt

kubectl delete pvc pvc-app
kubectl get pv pv-static
ssh worker-0 'sudo cat /mnt/data/file.txt'

kubectl delete pod user-pod2 --now
kubectl delete pvc pvc-app          # -> PV Released
kubectl delete pv pv-static         # admin dọn PV
ssh worker-0 'sudo rm -rf /mnt/data'  # dọn data thật trên host (Retain không tự xóa)
