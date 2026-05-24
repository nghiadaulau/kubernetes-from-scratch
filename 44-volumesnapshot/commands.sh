#!/usr/bin/env bash
# Lệnh hands-on bài: VolumeSnapshot và CSI snapshot
# Bài viết: https://kkloudtarus.net/blog/volumesnapshot-va-csi-snapshot
set -euo pipefail

# CRD (volumesnapshots, volumesnapshotcontents, volumesnapshotclasses + group...) từ external-snapshotter v8.2.0
kubectl apply -f .../client/config/crd/snapshot.storage.k8s.io_volumesnapshots.yaml
# ... (3 CRD chính)
# snapshot-controller (rbac + deployment) vào control plane
kubectl apply -f .../deploy/kubernetes/snapshot-controller/setup-snapshot-controller.yaml

kubectl get volumesnapshot snap1
kubectl get volumesnapshotcontent <name> -o jsonpath='{.status.snapshotHandle}'
aws ec2 describe-snapshots --snapshot-ids <snap-id>

kubectl exec restore-pod -- ls -la /data

kubectl exec src-pod -- sync          # đẩy page cache xuống block device
# tạo snap2, restore từ snap2:
kubectl exec restore2-pod -- cat /data/important.txt

kubectl delete pod restore2-pod src-pod --now
kubectl delete pvc restore2-pvc src-pvc            # -> EBS volumes tự xóa (Delete)
kubectl delete volumesnapshot snap1 snap2          # -> EBS snapshots tự xóa (Delete)
