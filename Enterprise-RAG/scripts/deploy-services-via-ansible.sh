#!/bin/bash
# Ansible-based deployment script for A100 setup
 
set -e
 
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
 
cd "$PROJECT_ROOT"
 
echo "Deploying Enterprise RAG with GPU support using Ansible..."
 
# Run the main Ansible playbook with config.yaml
ansible-playbook \
    -i deployment/inventory/sample/inventory.ini \
    deployment/playbooks/site.yml \
    -e @deployment/inventory/sample/config.yaml \
    -v
 
echo "Deployment completed! Checking status..."
kubectl get pods --all-namespaces
kubectl get services --all-namespaces
 
# Get service endpoints
echo ""
echo "Service endpoints:"
kubectl get ingress --all-namespaces
kubectl get services -o wide --all-namespaces | grep NodePort