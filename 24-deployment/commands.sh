#!/usr/bin/env bash
# Lệnh hands-on bài: Deployment: rollout và rollback
# Bài viết: https://kkloudtarus.net/blog/deployment-rollout-rollback
set -euo pipefail

kubectl get deploy rollout-demo
kubectl get rs,pods -l app=rollout-demo

POD=$(kubectl get pods -l app=rollout-demo -o jsonpath='{.items[0].metadata.name}')
kubectl get pod $POD -o jsonpath='pod={.metadata.name} ownerRS={.metadata.ownerReferences[0].name}{"\n"}'
kubectl get rs rollout-demo-7545d5669f -o jsonpath='rs={.metadata.name} ownerDeploy={.metadata.ownerReferences[0].name} hash={.metadata.labels.pod-template-hash}{"\n"}'

kubectl set image deployment/rollout-demo app=busybox:1.37
kubectl rollout status deployment/rollout-demo

kubectl get rs -l app=rollout-demo -o 'custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,READY:.status.readyReplicas,IMAGE:.spec.template.spec.containers[0].image'

kubectl rollout history deployment/rollout-demo

kubectl rollout undo deployment/rollout-demo
kubectl rollout status deployment/rollout-demo
kubectl get deployment rollout-demo -o jsonpath='image={.spec.template.spec.containers[0].image}{"\n"}'
kubectl get rs -l app=rollout-demo -o 'custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,IMAGE:.spec.template.spec.containers[0].image'

kubectl scale deployment/rollout-demo --replicas=4
kubectl get rs -l app=rollout-demo -o 'custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,IMAGE:.spec.template.spec.containers[0].image'
kubectl rollout history deployment/rollout-demo

kubectl delete deployment rollout-demo
