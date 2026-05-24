#!/usr/bin/env bash
# Lệnh hands-on bài: Vòng Đời Của Một Pod: Phase, Condition và restartPolicy
# Bài viết: https://kkloudtarus.net/blog/pod-lifecycle-phase-condition-restartpolicy
set -euo pipefail

kubectl get pod life-running -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'

kubectl get pods -o wide

kubectl get pod life-success -o jsonpath='phase={.status.phase}{"\n"}{.status.containerStatuses[0].state.terminated.reason} exit={.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'

kubectl get pod life-failed -o jsonpath='phase={.status.phase}{"\n"}{.status.containerStatuses[0].state.terminated.reason} exit={.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'
kubectl get pod life-failed -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'

kubectl get pod life-crash -o jsonpath='phase={.status.phase}{"\n"}restartCount={.status.containerStatuses[0].restartCount}{"\n"}lastTerminated={.status.containerStatuses[0].lastState.terminated.reason} exit={.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'

kubectl get pod life-crash -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}'

kubectl delete pod life-running life-success life-failed life-crash
