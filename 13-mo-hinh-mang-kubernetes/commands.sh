#!/usr/bin/env bash
# Lệnh hands-on bài: Mô Hình Mạng Của Kubernetes
# Bài viết: https://kkloudtarus.net/blog/mo-hinh-mang-kubernetes
set -euo pipefail

aws ec2 describe-instances --filters Name=tag:Name,Values=worker-0,worker-1 \
  --query 'Reservations[].Instances[].[Tags[?Key==`Name`]|[0].Value,SourceDestCheck]' --output text
