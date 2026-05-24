#!/usr/bin/env bash
# Lệnh hands-on bài: etcd: Quorum, Raft và Dựng Cluster Ba Node
# Bài viết: https://kkloudtarus.net/blog/etcd-bootstrap-cluster
set -euo pipefail

# chạy trên TỪNG controller (controller-0, controller-1, controller-2)
cd /tmp
VER=v3.6.11
curl -sL -o etcd.tar.gz \
  https://github.com/etcd-io/etcd/releases/download/${VER}/etcd-${VER}-linux-amd64.tar.gz
tar -xzf etcd.tar.gz
sudo cp etcd-${VER}-linux-amd64/etcd etcd-${VER}-linux-amd64/etcdctl /usr/local/bin/
sudo mkdir -p /etc/etcd /var/lib/etcd
sudo chmod 700 /var/lib/etcd
etcd --version | head -1

# từ workstation, trong thư mục ~/k8s-scratch/pki
for h in controller-0 controller-1 controller-2; do
  scp etcd-ca.pem etcd.pem etcd-key.pem ${h}:/tmp/
  ssh $h 'sudo cp /tmp/etcd-*.pem /etc/etcd/ && rm /tmp/etcd-*.pem'
done

sudo systemctl daemon-reload
sudo systemctl enable etcd

for h in controller-0 controller-1 controller-2; do
  ssh $h 'sudo systemctl start --no-block etcd'
done

sudo etcdctl member list \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/etcd/etcd-ca.pem \
  --cert=/etc/etcd/etcd.pem \
  --key=/etc/etcd/etcd-key.pem -w table

E="--cacert=/etc/etcd/etcd-ca.pem --cert=/etc/etcd/etcd.pem --key=/etc/etcd/etcd-key.pem"
sudo etcdctl endpoint health --cluster $E -w table

sudo etcdctl endpoint status --cluster $E -w table
