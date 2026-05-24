#!/usr/bin/env bash
# Lệnh hands-on bài: RBAC: Biến Danh Tính Thành Quyền
# Bài viết: https://kkloudtarus.net/blog/rbac
set -euo pipefail

SA=system:serviceaccount:rbac-demo:reader
kubectl auth can-i list   pods    --as=$SA -n rbac-demo
kubectl auth can-i create pods    --as=$SA -n rbac-demo
kubectl auth can-i list   secrets --as=$SA -n rbac-demo
kubectl auth can-i list   pods    --as=$SA -n default     # namespace khác

TOK=$(kubectl -n rbac-demo create token reader)
kubectl --kubeconfig=/dev/null --token="$TOK" --server=https://<apiserver> \
  --certificate-authority=ca.pem -n rbac-demo get pods
kubectl ... get secrets
kubectl ... run x --image=busybox

kubectl create -f - -o jsonpath='{.status.allowed} reason={.status.reason}' <<'EOF'
apiVersion: authorization.k8s.io/v1
kind: SubjectAccessReview
spec:
  user: system:serviceaccount:rbac-demo:reader
  resourceAttributes: {namespace: rbac-demo, verb: list, resource: pods}
EOF

kubectl -n rbac-demo create rolebinding view-binding \
  --clusterrole=view --serviceaccount=rbac-demo:viewer

SA=system:serviceaccount:rbac-demo:viewer
kubectl auth can-i get  pods     --as=$SA -n rbac-demo   # yes
kubectl auth can-i list services --as=$SA -n rbac-demo   # yes
kubectl auth can-i list secrets  --as=$SA -n rbac-demo   # no
kubectl auth can-i create pods   --as=$SA -n rbac-demo   # no
kubectl auth can-i get  pods     --as=$SA -n default     # no

kubectl get clusterrole view -o jsonpath='{range .rules[*]}{.resources}{"\n"}{end}' | grep secrets

kubectl delete namespace rbac-demo
