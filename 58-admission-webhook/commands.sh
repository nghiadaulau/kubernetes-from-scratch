#!/usr/bin/env bash
# Lệnh hands-on bài: Admission Webhook: Chen Vào Đường Ghi
# Bài viết: https://kkloudtarus.net/blog/admission-webhook
set -euo pipefail

openssl req -x509 -new -nodes -key ca.key -subj "/CN=webhook-ca" -out ca.crt
# server cert với subjectAltName = DNS:webhook.webhook-demo.svc, ký bởi CA trên
openssl x509 -req -in tls.csr -CA ca.crt -CAkey ca.key -extfile csr.cnf -out tls.crt

kubectl -n webhook-demo create secret tls webhook-tls --cert=tls.crt --key=tls.key
kubectl -n webhook-demo create configmap webhook-src --from-file=server.py
kubectl -n webhook-demo apply -f webhook-deploy.yaml   # Deployment + Service

kubectl label namespace wh-test webhook=enabled
kubectl -n wh-test run nolabel  --image=busybox:1.36 --command -- sleep 100000
kubectl -n wh-test run haslabel --image=busybox:1.36 --labels="team=blue" --command -- sleep 100000

kubectl -n default run free --image=busybox:1.36 --command -- sleep 100000

kubectl delete validatingwebhookconfiguration require-team-label    # xóa config TRƯỚC
kubectl delete namespace webhook-demo wh-test
