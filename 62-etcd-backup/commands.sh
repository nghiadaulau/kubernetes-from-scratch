#!/usr/bin/env bash
# Lệnh hands-on bài: Sao Lưu etcd và Xoay Certificate
# Bài viết: https://kkloudtarus.net/blog/etcd-backup-va-xoay-cert
set -euo pipefail

ssh controller-0
E="sudo etcdctl --cacert=/etc/etcd/etcd-ca.pem --cert=/etc/etcd/etcd.pem --key=/etc/etcd/etcd-key.pem"
$E --endpoints=https://10.0.1.11:2379,https://10.0.1.12:2379,https://10.0.1.13:2379 endpoint health -w table

$E snapshot save /tmp/etcd-backup.db

sudo etcdutl snapshot status /tmp/etcd-backup.db -w table

sudo etcdutl snapshot restore /tmp/etcd-backup.db --data-dir=/tmp/etcd-restore
sudo ls /tmp/etcd-restore/member

for c in ca kube-apiserver etcd admin front-proxy-ca; do
  printf "%-16s %s\n" "$c" "$(openssl x509 -in $c.pem -noout -enddate | cut -d= -f2)"
done

sudo rm -rf /tmp/etcd-backup.db /tmp/etcd-restore /tmp/etcdutl
