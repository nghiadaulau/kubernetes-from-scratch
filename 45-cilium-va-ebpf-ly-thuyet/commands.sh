#!/usr/bin/env bash
# Lệnh hands-on bài: Cilium và eBPF: vì sao thay kube-proxy
# Bài viết: https://kkloudtarus.net/blog/cilium-va-ebpf-ly-thuyet
set -euo pipefail

ssh worker-0 'sudo iptables -t nat -L KUBE-SERVICES | head; sudo iptables -t nat -S | wc -l'

ssh worker-0 'uname -r'      # 6.17.0-1015-aws
