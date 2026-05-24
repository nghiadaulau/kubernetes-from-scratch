#!/usr/bin/env bash
# Lệnh hands-on bài: Kiến Trúc Logging
# Bài viết: https://kkloudtarus.net/blog/logging-architecture
set -euo pipefail

kubectl -n log-demo run talker --image=busybox:1.36 -- \
  sh -c 'i=0; while true; do echo "dong log so $i tu talker"; i=$((i+1)); sleep 2; done'
kubectl -n log-demo logs talker --tail=2

ssh worker-0 'sudo ls /var/log/pods/log-demo_talker_<uid>/talker/'
ssh worker-0 'sudo tail -2 /var/log/pods/log-demo_talker_<uid>/talker/0.log'

ssh worker-0 'ls -l /var/log/containers/ | grep talker'

kubectl get --raw /api/v1/nodes/worker-0/proxy/configz | jq '.kubeletconfig |
  {containerLogMaxSize, containerLogMaxFiles}'

ssh worker-0    'sudo journalctl -u kubelet        -n 1 -o short-iso'
ssh controller-0 'sudo journalctl -u kube-apiserver -n 1 -o short-iso'

kubectl delete namespace log-demo
