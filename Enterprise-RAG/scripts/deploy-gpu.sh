#!/bin/bash
# Deployment script for A100 setup

set -e

PROJECT_ROOT="/home/hypersharp/Enterprise-RAG"
NAMESPACE="chatqa"

cd "$PROJECT_ROOT"

echo "Deploying Enterprise RAG with GPU support..."

# Create namespace if it doesn't exist
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Apply GPU operator if not already installed
echo "Checking for GPU operator..."
if ! kubectl get namespace gpu-operator &> /dev/null; then
    echo "Installing NVIDIA GPU operator..."
    kubectl apply -f deployment/components/gpu-operator/nvidia-gpu-operator.yaml
    echo "Waiting for GPU operator to be ready..."
    kubectl wait --for=condition=ready pod -l app=gpu-operator -n gpu-operator --timeout=300s
fi

# Deploy the GPU-optimized pipeline
echo "Deploying GPU pipeline configuration..."
kubectl apply -f deployment/pipelines/chatqa/reference-gpu.yaml

echo "Applying GPU resource configuration..."
kubectl apply -f deployment/pipelines/chatqa/resources-reference-gpu.yaml

# Apply model configurations
echo "Applying A100-optimized model configurations..."
kubectl create configmap model-config-a100 \
  --from-file=deployment/pipelines/chatqa/models-a100.yaml \
  -n ${NAMESPACE} \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Monitoring deployment status..."
kubectl get pods -n ${NAMESPACE}

echo "Waiting for vLLM pod to be ready..."
kubectl wait --for=condition=ready pod -l app=vllm -n ${NAMESPACE} --timeout=600s

echo "Deployment completed! Checking status..."
kubectl get pods -n ${NAMESPACE}
kubectl get services -n ${NAMESPACE}

echo "To monitor logs:"
echo "kubectl logs -f deployment/vllm -n ${NAMESPACE}"