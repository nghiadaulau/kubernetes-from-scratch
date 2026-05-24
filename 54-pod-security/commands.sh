#!/usr/bin/env bash
# Lệnh hands-on bài: Pod Security Standards và Admission
# Bài viết: https://kkloudtarus.net/blog/pod-security-standards-va-admission
set -euo pipefail

kubectl create namespace psa-demo
kubectl label namespace psa-demo \
  pod-security.kubernetes.io/enforce=restricted \
  pod-security.kubernetes.io/enforce-version=latest

kubectl -n psa-demo run plain --image=busybox:1.36 --command -- sleep 100000

kubectl -n psa-demo apply -f compliant.yaml
kubectl -n psa-demo get pod compliant

kubectl create namespace psa-warn
kubectl label namespace psa-warn pod-security.kubernetes.io/warn=baseline
# pod hostNetwork + privileged
kubectl -n psa-warn apply -f priv-pod.yaml

kubectl -n psa2 create deployment bad --image=busybox:1.36 -- sleep 100000
kubectl -n psa2 get deploy bad
kubectl -n psa2 get pods

kubectl -n psa2 get events | grep FailedCreate

kubectl delete namespace psa-demo psa-warn psa2
