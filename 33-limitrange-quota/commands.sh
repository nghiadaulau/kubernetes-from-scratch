#!/usr/bin/env bash
# Lệnh hands-on bài: LimitRange và ResourceQuota
# Bài viết: https://kkloudtarus.net/blog/limitrange-va-resourcequota
set -euo pipefail

kubectl apply -f pod-nolimits.yaml      # pod 'nolimits', không khai resources
kubectl get pod nolimits -n team-a -o jsonpath='requests={.spec.containers[0].resources.requests} limits={.spec.containers[0].resources.limits}{"\n"}'

kubectl apply -f pod-toobig.yaml        # requests/limits cpu = 800m

kubectl describe quota team-a-quota -n team-a

# tạo p2, p3 (đạt pods = 3/3), rồi thử p4:
kubectl apply -f pod-p4.yaml

kubectl delete namespace team-a
