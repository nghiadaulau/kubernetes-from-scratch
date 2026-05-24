#!/usr/bin/env bash
# Lệnh hands-on bài: kube-apiserver: Cổng Vào Cluster và Dây Chuyền Xử Lý Request
# Bài viết: https://kkloudtarus.net/blog/kube-apiserver-bootstrap
set -euo pipefail

# chạy trên TỪNG controller
VER=v1.36.1
BASE=https://dl.k8s.io/release/${VER}/bin/linux/amd64
for b in kube-apiserver kube-controller-manager kube-scheduler; do
  sudo curl -fSL -o /usr/local/bin/$b ${BASE}/$b
  sudo chmod +x /usr/local/bin/$b
done
sudo mkdir -p /var/lib/kubernetes

kube-apiserver --version

# từ workstation, trong ~/k8s-scratch/pki
FILES="ca.pem ca-key.pem kube-apiserver.pem kube-apiserver-key.pem \
  apiserver-kubelet-client.pem apiserver-kubelet-client-key.pem \
  apiserver-etcd-client.pem apiserver-etcd-client-key.pem etcd-ca.pem \
  service-account.pem service-account-key.pem \
  front-proxy-ca.pem front-proxy-client.pem front-proxy-client-key.pem \
  encryption-config.yaml"

for h in controller-0 controller-1 controller-2; do
  scp $FILES ${h}:/tmp/
  ssh $h 'sudo mkdir -p /var/lib/kubernetes && sudo mv /tmp/*.pem /tmp/encryption-config.yaml /var/lib/kubernetes/'
done

sudo systemctl daemon-reload
sudo systemctl enable kube-apiserver

for h in controller-0 controller-1 controller-2; do
  ssh $h 'sudo systemctl start kube-apiserver'
done

for h in controller-0 controller-1 controller-2; do
  printf "%-14s " "$h"
  ssh $h 'echo "healthz=$(curl -s --cacert /var/lib/kubernetes/ca.pem https://127.0.0.1:6443/healthz); active=$(systemctl is-active kube-apiserver)"'
done

# copy tạm cert admin lên controller-0 để test
curl -s --cacert ca.pem --cert admin.pem --key admin-key.pem \
  https://127.0.0.1:6443/api/v1/namespaces -o /dev/null -w "HTTP %{http_code}\n"
curl -s --cacert ca.pem --cert admin.pem --key admin-key.pem \
  https://127.0.0.1:6443/version

# tạo Secret "test-enc" với một trường pw
PW=$(echo -n 'supersecret' | base64)
curl -s --cacert ca.pem --cert admin.pem --key admin-key.pem \
  -XPOST -H 'Content-Type: application/json' \
  https://127.0.0.1:6443/api/v1/namespaces/default/secrets \
  -d '{"apiVersion":"v1","kind":"Secret","metadata":{"name":"test-enc"},"data":{"pw":"'$PW'"}}' \
  -o /dev/null -w "POST HTTP %{http_code}\n"

E="--cacert=/etc/etcd/etcd-ca.pem --cert=/etc/etcd/etcd.pem --key=/etc/etcd/etcd-key.pem"
sudo etcdctl get /registry/secrets/default/test-enc $E | hexdump -C | head -5

curl -s --cacert ca.pem --cert admin.pem --key admin-key.pem \
  -XDELETE https://127.0.0.1:6443/api/v1/namespaces/default/secrets/test-enc \
  -o /dev/null -w "DELETE HTTP %{http_code}\n"
