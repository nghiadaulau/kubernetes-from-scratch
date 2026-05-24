#!/usr/bin/env bash
# Lệnh hands-on bài: Dựng Sáu Máy EC2 và Chuẩn Bị Hệ Điều Hành
# Bài viết: https://kkloudtarus.net/blog/dung-ha-tang-ec2-va-chuan-bi-os
set -euo pipefail

export AWS_REGION=ap-southeast-1

aws ssm get-parameter \
  --name /aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
  --query 'Parameter.Value' --output text

export AMI=ami-04592e28abc2b9fc9

VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/16 \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=k8s-scratch-vpc},{Key=Project,Value=k8s-from-scratch}]' \
  --query 'Vpc.VpcId' --output text)
aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames '{"Value":true}'
echo $VPC_ID

IGW_ID=$(aws ec2 create-internet-gateway \
  --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Project,Value=k8s-from-scratch}]' \
  --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 attach-internet-gateway --vpc-id $VPC_ID --internet-gateway-id $IGW_ID

SUBNET_ID=$(aws ec2 create-subnet --vpc-id $VPC_ID \
  --cidr-block 10.0.1.0/24 --availability-zone ${AWS_REGION}a \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Project,Value=k8s-from-scratch}]' \
  --query 'Subnet.SubnetId' --output text)
aws ec2 modify-subnet-attribute --subnet-id $SUBNET_ID --map-public-ip-on-launch

RTB_ID=$(aws ec2 create-route-table --vpc-id $VPC_ID \
  --tag-specifications 'ResourceType=route-table,Tags=[{Key=Project,Value=k8s-from-scratch}]' \
  --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-route --route-table-id $RTB_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID
aws ec2 associate-route-table --route-table-id $RTB_ID --subnet-id $SUBNET_ID

SG_ID=$(aws ec2 create-security-group --group-name k8s-scratch-sg \
  --description "k8s from scratch lab" --vpc-id $VPC_ID \
  --tag-specifications 'ResourceType=security-group,Tags=[{Key=Project,Value=k8s-from-scratch}]' \
  --query 'GroupId' --output text)

MYIP=$(curl -s https://checkip.amazonaws.com)   # IP công khai của máy bạn

# SSH + apiserver từ IP của bạn
aws ec2 authorize-security-group-ingress --group-id $SG_ID \
  --ip-permissions \
    "IpProtocol=tcp,FromPort=22,ToPort=22,IpRanges=[{CidrIp=${MYIP}/32,Description=ssh}]" \
    "IpProtocol=tcp,FromPort=6443,ToPort=6443,IpRanges=[{CidrIp=${MYIP}/32,Description=kube-apiserver}]"

# Mọi traffic nội bộ giữa các thành viên cùng SG
aws ec2 authorize-security-group-ingress --group-id $SG_ID \
  --ip-permissions "IpProtocol=-1,UserIdGroupPairs=[{GroupId=${SG_ID},Description=intra-cluster}]"

mkdir -p ~/k8s-scratch && cd ~/k8s-scratch
aws ec2 create-key-pair --key-name k8s-scratch \
  --query 'KeyMaterial' --output text > k8s-scratch.pem
chmod 600 k8s-scratch.pem

launch() {  # tên  ip  loại
  local id=$(aws ec2 run-instances \
    --image-id $AMI --instance-type $3 --key-name k8s-scratch \
    --subnet-id $SUBNET_ID --security-group-ids $SG_ID \
    --private-ip-address $2 \
    --block-device-mappings 'DeviceName=/dev/sda1,Ebs={VolumeSize=20,VolumeType=gp3}' \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$1},{Key=Project,Value=k8s-from-scratch}]" \
    --query 'Instances[0].InstanceId' --output text)
  echo "$1 ($2, $3) -> $id"
  aws ec2 modify-instance-attribute --instance-id $id --no-source-dest-check
}

launch lb-0         10.0.1.10 t3.small
launch controller-0 10.0.1.11 t3.medium
launch controller-1 10.0.1.12 t3.medium
launch controller-2 10.0.1.13 t3.medium
launch worker-0     10.0.1.20 t3.medium
launch worker-1     10.0.1.21 t3.medium

aws ec2 wait instance-running \
  --filters Name=tag:Project,Values=k8s-from-scratch

aws ec2 describe-instances \
  --filters Name=tag:Project,Values=k8s-from-scratch Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[].[Tags[?Key==`Name`]|[0].Value, PrivateIpAddress, PublicIpAddress, InstanceType]' \
  --output table

LB_ID=$(aws ec2 describe-instances \
  --filters Name=tag:Name,Values=lb-0 Name=instance-state-name,Values=running \
  --query 'Reservations[0].Instances[0].InstanceId' --output text)

EIP_ALLOC=$(aws ec2 allocate-address --domain vpc \
  --tag-specifications 'ResourceType=elastic-ip,Tags=[{Key=Project,Value=k8s-from-scratch}]' \
  --query 'AllocationId' --output text)
aws ec2 associate-address --instance-id $LB_ID --allocation-id $EIP_ALLOC

aws ec2 describe-addresses --allocation-ids $EIP_ALLOC --query 'Addresses[0].PublicIp' --output text

cat > ~/k8s-scratch/ssh_config <<'EOF'
Host *
  User ubuntu
  IdentityFile ~/k8s-scratch/k8s-scratch.pem
  IdentitiesOnly yes
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null
  LogLevel ERROR

Host lb-0          
  HostName 203.0.113.10
Host controller-0  
  HostName 203.0.113.11
Host controller-1  
  HostName 203.0.113.12
Host controller-2  
  HostName 203.0.113.13
Host worker-0      
  HostName 203.0.113.20
Host worker-1      
  HostName 203.0.113.21
EOF

ssh -F ~/k8s-scratch/ssh_config controller-0 'hostname; lsb_release -ds; uname -r'

HOSTS_BLOCK='10.0.1.10 lb-0
10.0.1.11 controller-0
10.0.1.12 controller-1
10.0.1.13 controller-2
10.0.1.20 worker-0
10.0.1.21 worker-1'

for host in lb-0 controller-0 controller-1 controller-2 worker-0 worker-1; do
  echo "== $host =="
  ssh -F ~/k8s-scratch/ssh_config $host "sudo hostnamectl set-hostname $host && \
    printf '%s\n' '$HOSTS_BLOCK' | sudo tee /etc/k8s-hosts >/dev/null && \
    ( echo '# k8s-scratch'; cat /etc/k8s-hosts ) | sudo tee -a /etc/hosts >/dev/null && \
    echo hostname=\$(hostname)"
done

for host in controller-0 controller-1 controller-2 worker-0 worker-1; do
  echo "== $host =="
  ssh -F ~/k8s-scratch/ssh_config $host 'bash -s' <<'PREP'
set -e
# Kernel modules
printf 'overlay\nbr_netfilter\n' | sudo tee /etc/modules-load.d/k8s.conf >/dev/null
sudo modprobe overlay && sudo modprobe br_netfilter

# sysctl
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf >/dev/null
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sudo sysctl --system >/dev/null

# Tắt swap
sudo swapoff -a
sudo sed -i '/\bswap\b/s/^/#/' /etc/fstab 2>/dev/null || true

# Kiểm chứng
echo "modules: $(lsmod | grep -E '^(overlay|br_netfilter)' | awk '{print $1}' | sort | tr '\n' ' ')"
echo "ip_forward=$(cat /proc/sys/net/ipv4/ip_forward) bridge-nf=$(cat /proc/sys/net/bridge/bridge-nf-call-iptables)"
echo "swap: $(free -h | awk '/Swap/{print $2}')"
PREP
done

cd ~/k8s-scratch
curl -sLO https://dl.k8s.io/release/v1.36.1/bin/darwin/arm64/kubectl
chmod +x kubectl
./kubectl version --client

# macOS
brew install cfssl

# hoặc Linux:
# curl -sL -o /usr/local/bin/cfssl     https://github.com/cloudflare/cfssl/releases/download/v1.6.5/cfssl_1.6.5_linux_amd64
# curl -sL -o /usr/local/bin/cfssljson https://github.com/cloudflare/cfssl/releases/download/v1.6.5/cfssljson_1.6.5_linux_amd64
# chmod +x /usr/local/bin/cfssl /usr/local/bin/cfssljson

cfssl version

# Lấy danh sách instance id theo tag rồi stop tất cả
IDS=$(aws ec2 describe-instances \
  --filters Name=tag:Project,Values=k8s-from-scratch Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[].InstanceId' --output text)
aws ec2 stop-instances --instance-ids $IDS

aws ec2 start-instances --instance-ids $IDS
