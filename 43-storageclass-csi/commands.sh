#!/usr/bin/env bash
# Lệnh hands-on bài: StorageClass, dynamic provisioning và EBS CSI
# Bài viết: https://kkloudtarus.net/blog/storageclass-dynamic-provisioning-ebs-csi
set -euo pipefail

# tạo role tin cậy ec2, gắn managed policy AmazonEBSCSIDriverPolicy,
# tạo instance profile, associate vào 2 worker
aws iam create-role --role-name k8s-scratch-ebs-csi --assume-role-policy-document file://ec2-trust.json
aws iam attach-role-policy --role-name k8s-scratch-ebs-csi \
  --policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy
aws iam create-instance-profile --instance-profile-name k8s-scratch-ebs-csi
aws iam add-role-to-instance-profile --instance-profile-name k8s-scratch-ebs-csi --role-name k8s-scratch-ebs-csi
aws ec2 associate-iam-instance-profile --instance-id <worker-0> --iam-instance-profile Name=k8s-scratch-ebs-csi
aws ec2 associate-iam-instance-profile --instance-id <worker-1> --iam-instance-profile Name=k8s-scratch-ebs-csi

kubectl apply -k "github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/?ref=v1.50.0"
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-ebs-csi-driver

kubectl get pvc pvc-dyn ; kubectl get pv

kubectl get pv     # PV giờ TỰ SINH
kubectl get pv <name> -o jsonpath='{.spec.csi.volumeHandle}'
aws ec2 describe-volumes --volume-ids <vol-id>
kubectl exec dyn-pod -- cat /data/f.txt

kubectl delete pod dyn-pod ; kubectl delete pvc pvc-dyn
kubectl get pv                                   # No resources found
aws ec2 describe-volumes --volume-ids vol-07fb135ac8ea0717a

kubectl delete pod dyn-pod --now ; kubectl delete pvc pvc-dyn    # -> EBS volume tự xóa
