#!/usr/bin/env bash
# Lệnh hands-on bài: Secret, Lối Vòng và Hardening
# Bài viết: https://kkloudtarus.net/blog/secrets-va-hardening
set -euo pipefail

kubectl -n sec56 create secret generic topsecret --from-literal=password=hunter2
# đọc thẳng từ etcd trên controller-0
sudo etcdctl --cacert=/etc/etcd/etcd-ca.pem --cert=/etc/etcd/etcd.pem --key=/etc/etcd/etcd-key.pem \
  get /registry/secrets/sec56/topsecret

SA=system:serviceaccount:sec56:creator
kubectl auth can-i get secrets --as=$SA -n sec56   # no
kubectl auth can-i create pods --as=$SA -n sec56   # yes

kubectl --token="$TOK" ... -n sec56 get secret topsecret

kubectl --token="$TOK" ... -n sec56 apply -f leak.yaml     # pod/leak created
kubectl --token="$TOK" ... -n sec56 logs leak

kubectl delete namespace sec56
