#!/usr/bin/env bash
# Lệnh hands-on bài: Disruption và PodDisruptionBudget
# Bài viết: https://kkloudtarus.net/blog/disruptions-va-pod-disruption-budget
set -euo pipefail

kubectl get pods -l app=pdb-demo
kubectl get pdb pdb-demo
kubectl get pdb pdb-demo -o jsonpath='currentHealthy={.status.currentHealthy} desiredHealthy={.status.desiredHealthy} disruptionsAllowed={.status.disruptionsAllowed} expectedPods={.status.expectedPods}{"\n"}'

P1=pdb-demo-84645454b8-km7bc ; P2=pdb-demo-84645454b8-t9ks9
echo '{"apiVersion":"policy/v1","kind":"Eviction","metadata":{"name":"'$P1'","namespace":"default"}}' > /tmp/ev1.json
echo '{"apiVersion":"policy/v1","kind":"Eviction","metadata":{"name":"'$P2'","namespace":"default"}}' > /tmp/ev2.json

kubectl create --raw /api/v1/namespaces/default/pods/$P1/eviction -f /tmp/ev1.json
kubectl create --raw /api/v1/namespaces/default/pods/$P2/eviction -f /tmp/ev2.json

kubectl get pods -l app=pdb-demo
kubectl get pdb pdb-demo -o jsonpath='disruptionsAllowed={.status.disruptionsAllowed} currentHealthy={.status.currentHealthy}{"\n"}'

kubectl delete deployment pdb-demo
kubectl delete pdb pdb-demo
