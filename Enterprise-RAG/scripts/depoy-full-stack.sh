#!/bin/bash
# Master deployment script for Enterprise RAG on A100
 
set -e
 
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
 
echo "Starting full Enterprise RAG deployment on Azure A100..."

# Step 0.5: Setup VM prerequisites
echo "Step 0.5: Installing prerequisites on VM..."
bash "$SCRIPT_DIR/setup-vm-prerequisites.sh"

 
# # Step 1: Setup Azure VM for GPU        !!1 Omitted for now!!
# echo "Step 1: Setting up Azure VM for GPU support..."
# bash "$SCRIPT_DIR/setup-azure-gpu.sh"
 
# Step 2: Build GPU containers
# echo "Step 2: Building GPU-optimized containers..."
# bash "$SCRIPT_DIR/build-gpu.sh"
 
# Step 3: Deploy to Kubernetes
echo "Step 3: Deploying to Kubernetes..."
bash "$SCRIPT_DIR/deploy-services-via-ansible.sh"
 
# Step 4: Run tests
# echo "Step 4: Testing deployment..."
# sleep 60  # Wait for services to fully start
# bash "$SCRIPT_DIR/test-gpu.sh"
 
echo "Full deployment completed successfully!"
echo "Access the RAG system at the service endpoints shown above."