#!/usr/bin/env bash
# Lệnh hands-on bài: Ephemeral container và kubectl debug
# Bài viết: https://kkloudtarus.net/blog/ephemeral-containers-va-kubectl-debug
set -euo pipefail

kubectl exec -it noshell -- /bin/sh -c 'echo hi'

kubectl debug noshell -it --image=busybox:1.36 --target=app --container=debugger
# (ở đây chạy non-interactive để chụp output:)
kubectl debug noshell -it=false --image=busybox:1.36 --target=app --container=debugger -- ps -ef

kubectl get pod noshell -o jsonpath='{range .spec.ephemeralContainers[*]}name={.name} image={.image} target={.targetContainerName}{"\n"}{end}'
kubectl get pod noshell -o jsonpath='{range .status.ephemeralContainerStatuses[*]}name={.name} state={.state}{"\n"}{end}'

kubectl get pod noshell
kubectl get pod noshell -o jsonpath='app.restartCount={.status.containerStatuses[0].restartCount}{"\n"}'

kubectl debug noshell -it=false --copy-to=noshell-dbg \
  --image=busybox:1.36 --container=debugger --share-processes -- sleep 3600

kubectl get pod noshell-dbg -o jsonpath='{range .spec.containers[*]}container={.name} image={.image}{"\n"}{end}'

kubectl exec noshell-dbg -c debugger -- ps -ef

kubectl debug node/worker-0 -it=false --image=busybox:1.36 --container=nodedbg -- ls /host

kubectl debug node/worker-0 -it=false --image=busybox:1.36 --container=nodedbg -- cat /host/etc/hostname
# worker-0
ssh worker-0 hostname
# worker-0

kubectl delete pod noshell noshell-dbg --now
# xóa pod debug node (tự sinh ở namespace default):
kubectl delete pod -l '!app' --field-selector=status.phase=Succeeded --now
kubectl get pods -o name | grep node-debugger | xargs -r kubectl delete
