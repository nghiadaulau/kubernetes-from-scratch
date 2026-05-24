#!/usr/bin/env bash
# Lệnh hands-on bài: controller-manager và scheduler: Control Loop và Leader Election
# Bài viết: https://kkloudtarus.net/blog/controller-manager-va-scheduler
set -euo pipefail

# từ workstation, trong ~/k8s-scratch/pki
for h in controller-0 controller-1 controller-2; do
  scp kube-controller-manager.kubeconfig kube-scheduler.kubeconfig ${h}:/tmp/
  ssh $h 'sudo mv /tmp/kube-controller-manager.kubeconfig /tmp/kube-scheduler.kubeconfig /var/lib/kubernetes/'
done

sudo tee /var/lib/kubernetes/kube-scheduler.yaml >/dev/null <<'EOF'
apiVersion: kubescheduler.config.k8s.io/v1
kind: KubeSchedulerConfiguration
clientConnection:
  kubeconfig: /var/lib/kubernetes/kube-scheduler.kubeconfig
leaderElection:
  leaderElect: true
EOF

sudo systemctl daemon-reload
sudo systemctl enable kube-controller-manager kube-scheduler

for h in controller-0 controller-1 controller-2; do
  ssh $h 'sudo systemctl start kube-controller-manager kube-scheduler'
done

for h in controller-0 controller-1 controller-2; do
  printf "%-14s cm=%s sched=%s\n" "$h" \
    "$(ssh $h 'systemctl is-active kube-controller-manager')" \
    "$(ssh $h 'systemctl is-active kube-scheduler')"
done

> ls -l /usr/local/bin/kube-controller-manager   # 12582912 — quá nhỏ!
> sudo curl -fSL -o /usr/local/bin/kube-controller-manager \
>   https://dl.k8s.io/release/v1.36.1/bin/linux/amd64/kube-controller-manager
> sudo chmod +x /usr/local/bin/kube-controller-manager
> sudo systemctl restart kube-controller-manager
>

C="--cacert ca.pem --cert admin.pem --key admin-key.pem"
curl -s $C "https://127.0.0.1:6443/apis/coordination.k8s.io/v1/namespaces/kube-system/leases" \
  | python3 -c 'import sys,json; d=json.load(sys.stdin); [print(i["metadata"]["name"],"->",i["spec"].get("holderIdentity")) for i in d["items"]]'
