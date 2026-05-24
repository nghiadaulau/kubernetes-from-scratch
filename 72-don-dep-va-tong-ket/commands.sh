#!/usr/bin/env bash
# Lệnh hands-on bài: Dọn Dẹp Toàn Bộ và Tổng Kết
# Bài viết: https://kkloudtarus.net/blog/don-dep-va-tong-ket
set -euo pipefail

REGION=ap-southeast-1
aws ec2 terminate-instances --region $REGION --instance-ids \
  i-01e955f527ff25a57 i-05d8b7584a933394a i-07d62211877ed360b \
  i-0ee0d05a3f68f2b73 i-0a33782c408f5bf09 i-0f1ab7628507cb9cd
aws ec2 wait instance-terminated --region $REGION --instance-ids <6 id>

aws ec2 describe-volumes --region $REGION \
  --query 'Volumes[?State==`available`].VolumeId'

aws ec2 release-address --region $REGION --allocation-id <alloc-id-của-203.0.113.10>

aws iam remove-role-from-instance-profile --instance-profile-name k8s-scratch-ebs-csi --role-name k8s-scratch-ebs-csi
aws iam delete-instance-profile --instance-profile-name k8s-scratch-ebs-csi
aws iam detach-role-policy --role-name k8s-scratch-ebs-csi --policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy
aws iam delete-role --role-name k8s-scratch-ebs-csi

aws ec2 delete-key-pair --region $REGION --key-name k8s-scratch
# xóa security group + subnet + VPC dành riêng nếu có (sau khi không còn ENI nào dùng)
