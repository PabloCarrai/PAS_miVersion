#!/bin/bash
set -Eeuo pipefail


instalar_k8s() {
    {
        export DEBIAN_FRONTEND=noninteractive

        swapoff -a
        sed -i '/\sswap\s/ s/^/#/' /etc/fstab

        cat > /etc/modules-load.d/k8s.conf <<'EOF'
overlay
br_netfilter
EOF

        modprobe overlay
        modprobe br_netfilter

        cat > /etc/sysctl.d/k8s.conf <<'EOF'
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF

        sysctl --system

        apt-get update
        apt-get install -y containerd

        mkdir -p /etc/containerd
        containerd config default > /etc/containerd/config.toml
        sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

        if ! grep -q 'SystemdCgroup = true' /etc/containerd/config.toml; then
            return 1
        fi

        systemctl enable --now containerd

        apt-get update
        apt-get install -y apt-transport-https ca-certificates curl gpg

        mkdir -p -m 755 /etc/apt/keyrings
        curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.38/deb/Release.key \
            | gpg --dearmor --batch --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

        chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg

        cat > /etc/apt/sources.list.d/kubernetes.list <<'EOF'
deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.38/deb/ /
EOF

        apt-get update
        apt-get install -y kubelet kubeadm kubectl
        apt-mark hold kubelet kubeadm kubectl
    } >/dev/null 2>&1
}

if [ "$EUID" -eq 0 ]; then
    echo "A instalar se ha dicho"
    instalar_k8s
else
    echo "No tienes permisos de sudo o root. "
	echo "A Mariana le caes mal."
    exit 1
fi
