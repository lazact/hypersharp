#!/bin/bash
# Setup prerequisites on Azure VM for Enterprise RAG deployment

set -e

echo "Setting up prerequisites on Azure VM..."

# Update system
echo "Updating system packages..."
sudo apt update && sudo apt upgrade -y

# Install basic tools
echo "Installing basic tools..."
sudo apt install -y \
    curl \
    wget \
    git \
    vim \
    htop \
    unzip \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release

# Install Python 3.10+ and pip
# echo "Installing Python and pip..."
# sudo apt install -y python3 python3-pip python3-venv python3-dev
# python3 --version

# Install Ansible
echo "Installing Ansible..."
sudo apt update
sudo apt install -y ansible
ansible --version

# # Install Docker
# echo "Installing Docker..."
# curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
# echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
# sudo apt update
# sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
# sudo usermod -aG docker $USER

# Install kubectl
echo "Installing kubectl..."
curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kubernetes-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/kubernetes-archive-keyring.gpg] https://apt.kubernetes.io/ kubernetes-xenial main" | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt update
sudo apt install -y kubectl
kubectl version --client

# Install Helm
echo "Installing Helm..."
curl https://baltocdn.com/helm/signing.asc | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/helm.gpg] https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
sudo apt update
sudo apt install -y helm
helm version

# Install kind (Kubernetes in Docker) for local cluster
echo "Installing kind..."
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
kind version

# # Install NVIDIA Docker runtime (for GPU support)
# echo "Installing NVIDIA Container Toolkit..."
# distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
# curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
# curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
# sudo apt update
# sudo apt install -y nvidia-container-toolkit
# sudo systemctl restart docker

# Install Python packages for the project
echo "Installing Python packages..."
pip3 install --user --upgrade pip
pip3 install --user \
    requests \
    pyyaml \
    jinja2 \
    kubernetes \
    docker \
    huggingface-hub \
    transformers

# Install Azure CLI (if needed for storage integration)
# echo "Installing Azure CLI..."
# curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
# az --version

# Create directories
echo "Creating project directories..."
mkdir -p ~/.kube
mkdir -p ~/hypersharp/logs

# # Setup Git (if not done)
# echo "Setting up Git configuration..."
# git config --global user.name "HyperSharp"
# git config --global user.email "admin@hypersharp.com"

# Clone the project if not already present
if [ ! -d "~/hypersharp/Enterprise-RAG" ]; then
    echo "Cloning Enterprise RAG project..."
    cd ~/hypersharp
    git clone https://git.comtrade.com/hypersharp/hypersharp.git
    cd Enterprise-RAG
fi

# Setup local Kubernetes cluster with kind
echo "Setting up local Kubernetes cluster with kind..."
cat << EOF > kind-config.yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  extraMounts:
  - hostPath: /dev/null
    containerPath: /dev/null
  extraPortMappings:
  - containerPort: 30000
    hostPort: 30000
    protocol: TCP
  - containerPort: 30001
    hostPort: 30001
    protocol: TCP
  - containerPort: 30002
    hostPort: 30002
    protocol: TCP
EOF

kind create cluster --config=kind-config.yaml --name=hypersharp-rag
kubectl cluster-info --context kind-hypersharp-rag

# Install NVIDIA device plugin for Kubernetes
echo "Installing NVIDIA device plugin..."
kubectl apply -f https://raw.githubusercontent.com/NVIDIA/k8s-device-plugin/v0.14.1/nvidia-device-plugin.yml

# Verify GPU access
echo "Verifying GPU access..."
nvidia-smi || echo "Warning: nvidia-smi not available. GPU drivers may need installation."

echo "Prerequisites installation completed!"
echo ""
echo "Installed components:"
echo "- Python $(python3 --version)"
echo "- Ansible $(ansible --version | head -n1)"
echo "- Docker $(docker --version)"
echo "- kubectl $(kubectl version --client --short)"
echo "- Helm $(helm version --short)"
echo "- kind $(kind version)"
echo "- Azure CLI $(az --version | head -n1)"
echo ""
echo "Next steps:"
echo "1. Log out and log back in (for Docker group membership)"
echo "2. Update your config.yaml with:"
echo "   - kubeconfig: /home/hypersharp/.kube/config"
echo "   - huggingToken: your_token_here"
echo "3. Run: bash scripts/deploy-full-stack.sh"