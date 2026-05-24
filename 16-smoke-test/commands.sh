#!/usr/bin/env bash
# Lệnh hands-on bài: Smoke Test: Cả Cluster Chạy Cùng Nhau
# Bài viết: https://kkloudtarus.net/blog/smoke-test-toan-cluster
set -euo pipefail

cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: registry.k8s.io/e2e-test-images/agnhost:2.52
          args: ["netexec", "--http-port=8080"]
          ports:
            - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 8080
EOF

kubectl rollout status deploy/web
kubectl get pods -l app=web -o wide

kubectl get svc web
kubectl get endpointslices -l kubernetes.io/service-name=web

kubectl run client --image=busybox:1.36 --restart=Never --command -- sleep 3600
kubectl exec client -- sh -c 'for i in 1 2 3 4 5 6; do wget -qO- http://web/hostname; echo; done'

kubectl exec client -- nslookup web.default.svc.cluster.local

POD=$(kubectl get pod -l app=web -o jsonpath='{.items[0].metadata.name}')
kubectl logs $POD --tail=3
kubectl exec $POD -- hostname

kubectl port-forward svc/web 18080:80 &
curl -s http://127.0.0.1:18080/hostname; echo

kubectl delete pod $POD
sleep 4
kubectl get pods -l app=web

kubectl scale deploy/web --replicas=4
kubectl rollout status deploy/web
kubectl get deploy web

kubectl delete deploy web
kubectl delete svc web
kubectl delete pod client
