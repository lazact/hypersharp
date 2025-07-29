#!/bin/bash
# Build script for GPU-optimized containers

set -e

echo "Building GPU-optimized Docker images for A100..."

# Set variables
PROJECT_ROOT="/home/hypersharp/Enterprise-RAG"
DOCKER_REGISTRY="hypersharp.azurecr.io"  
VERSION="v1.0-a100"

cd "$PROJECT_ROOT"

echo "Building vLLM GPU container..."
cd src/comps/llms/impl/model_server/vllm/docker/gpu
docker build -t enterprise-rag-vllm-gpu:${VERSION} .
docker tag enterprise-rag-vllm-gpu:${VERSION} ${DOCKER_REGISTRY}/enterprise-rag-vllm-gpu:${VERSION}

echo "Building other GPU-optimized containers if needed..."
# Add other container builds here

echo "Testing GPU access in vLLM container..."
docker run --rm --gpus all enterprise-rag-vllm-gpu:${VERSION} nvidia-smi

echo "Build completed successfully!"
echo "To push to registry, run:"
echo "docker push ${DOCKER_REGISTRY}/enterprise-rag-vllm-gpu:${VERSION}"