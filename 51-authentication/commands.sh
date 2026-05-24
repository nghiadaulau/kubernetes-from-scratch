#!/usr/bin/env bash
# Lệnh hands-on bài: Authentication và Đường Vào API Server
# Bài viết: https://kkloudtarus.net/blog/authentication-va-api-access
set -euo pipefail

ssh controller-0 'grep -oE "\-\-(client-ca-file|service-account-key-file|anonymous-auth)[^ ]*" \
  /etc/systemd/system/kube-apiserver.service'

openssl x509 -in admin.pem -noout -subject

kubectl auth whoami

kubectl get clusterrolebinding cluster-admin \
  -o jsonpath='{.roleRef.kind}/{.roleRef.name} <- {.subjects[0].kind}/{.subjects[0].name}'

kubectl create namespace authn-demo
kubectl -n authn-demo create serviceaccount bot
TOK=$(kubectl -n authn-demo create token bot --duration=10m)

kubectl --kubeconfig=/dev/null --token="$TOK" \
  --server=https://10.0.1.10:6443 --certificate-authority=ca.pem auth whoami

echo "$TOK" | cut -d. -f2 | base64 -d | python3 -m json.tool

curl -s --cacert ca.pem https://10.0.1.10:6443/api/v1/namespaces/default/pods

kubectl delete namespace authn-demo
