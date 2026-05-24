# Kubernetes Từ Số Không

Manifest, YAML và lệnh hands-on đi kèm series blog **"Kubernetes Từ Số Không"** —
dựng một cụm Kubernetes HA hoàn chỉnh bằng tay (không kubeadm), từ certificate đầu
tiên tới một cụm vận hành đầy đủ, rồi dùng chính nó để deep-dive gần như toàn bộ
concept của Kubernetes.

📖 **Đọc series:** https://kkloudtarus.net/blog/series/kubernetes-tu-so-khong

## Repo này có gì

Mỗi thư mục `NN-*` ứng với một bài trong series, chứa:

- `manifests.yaml` — các manifest YAML dùng trong bài (Pod, Deployment, NetworkPolicy,
  CRD, policy…), ngăn cách bằng `---`.
- `commands.sh` — các lệnh hands-on chạy trong bài (kubectl, openssl, helm, aws…).
- `README.md` — link tới bài viết tương ứng.

> ⚠️ `commands.sh` là **lệnh thực hành trích từ bài**, không phải script tự động hoá
> đầu-cuối. Chúng được chạy tuần tự trên một cụm test, nhiều lệnh phụ thuộc trạng thái
> của bước trước. Đọc kèm bài viết để hiểu ngữ cảnh trước khi chạy.

## Môi trường

- **Kubernetes v1.36.1**, test thật trên **AWS EC2** (1 LB HAProxy + 3 control plane
  stacked-etcd + 2 worker), etcd v3.6, containerd v2, Cilium 1.19 (eBPF, kube-proxy-less).
- Mọi giá trị nhạy cảm đã được che: IP công khai → dải tài liệu `203.0.113.0/24`
  (RFC 5737), IP nội bộ giữ `10.0.1.x`. **Không có** key/cert/credential trong repo này.

## Lộ trình

| Part | Bài | Nội dung |
|------|-----|----------|
| I | 00–16 | Dựng cụm tay: PKI/TLS, etcd, control plane, kubelet/CRI, mạng pod, CoreDNS, smoke test |
| II–III | 17–23 | Vòng đời request, Pod (lifecycle, init/sidecar, probes, ephemeral, QoS, PDB) |
| IV | 24–27 | Controllers: Deployment, StatefulSet, DaemonSet, Job/CronJob |
| V–VI | 28–33 | Labels/selectors, finalizers/GC, object management, ConfigMap/Secret, LimitRange/Quota |
| VII–VIII | 34–40 | Scheduling (affinity, taint, topology, priority, eviction), HPA/VPA |
| IX | 41–44 | Storage: volumes, PV/PVC, StorageClass + EBS CSI, VolumeSnapshot |
| X | 45–50 | Networking nâng cao: Cilium/eBPF, NetworkPolicy, Ingress, Gateway API, LB IPAM |
| XI | 51–56 | Bảo mật: authn, RBAC, ServiceAccount, Pod Security, seccomp/AppArmor, Secret hardening |
| XII | 57–61 | Mở rộng API: CRD, admission webhook, operator, API aggregation, device plugin |
| XIII | 62–67 | Vận hành: etcd backup, upgrade, cgroup/GC, logging, metrics/APF, leader election |
| XIV | 68–71 | Tính năng mới v1.36: CEL admission policy, in-place resize, storage mới, kubelet authz |
| XV | 72 | Dọn dẹp hạ tầng + tổng kết |

Bài 00–02 là lý thuyết (không có manifest) nên không có thư mục riêng.

## License

MIT — dùng tự do cho học tập.
