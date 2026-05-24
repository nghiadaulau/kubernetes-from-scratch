#!/usr/bin/env bash
# Lệnh hands-on bài: Job, CronJob và TTL
# Bài viết: https://kkloudtarus.net/blog/job-cronjob-ttl
set -euo pipefail

kubectl get job job-once
kubectl get pods -l job-name=job-once
kubectl get job job-once -o jsonpath='succeeded={.status.succeeded} complete={.status.conditions[?(@.type=="Complete")].status}{"\n"}'

kubectl get job job-parallel
kubectl get pods -l job-name=job-parallel --no-headers | wc -l

kubectl get job job-fail
kubectl get pods -l job-name=job-fail --no-headers | awk '{print $1,$3}'
kubectl get job job-fail -o jsonpath='failed={.status.failed} reason={.status.conditions[?(@.type=="Failed")].reason} msg={.status.conditions[?(@.type=="Failed")].message}{"\n"}'

kubectl get job job-ttl

kubectl get cronjob cron-demo
kubectl get jobs
kubectl logs job/cron-demo-29659227

kubectl get job cron-demo-29659227 -o jsonpath='ownerKind={.metadata.ownerReferences[0].kind} ownerName={.metadata.ownerReferences[0].name}{"\n"}'
# ownerKind=CronJob ownerName=cron-demo

kubectl delete cronjob cron-demo
kubectl delete job --all
