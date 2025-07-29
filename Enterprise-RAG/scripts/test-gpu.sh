#!/bin/bash
# Test script for GPU deployment

set -e

NAMESPACE="chatqa"
VLLM_SERVICE="vllm-svc"
HOST_IP="52.234.123.246"

echo "Testing GPU deployment..."

# Check if vLLM service is running
echo "Checking vLLM service status..."
kubectl get service ${VLLM_SERVICE} -n ${NAMESPACE}

# Get service endpoint
VLLM_ENDPOINT=$(kubectl get service ${VLLM_SERVICE} -n ${NAMESPACE} -o jsonpath='{.spec.clusterIP}')
VLLM_PORT=$(kubectl get service ${VLLM_SERVICE} -n ${NAMESPACE} -o jsonpath='{.spec.ports[0].port}')

echo "vLLM endpoint: http://${VLLM_ENDPOINT}:${VLLM_PORT}"

# Test health endpoint
echo "Testing health endpoint..."
kubectl exec -n ${NAMESPACE} deployment/vllm -- curl -f http://${HOST_IP}:8000/health

# Test models endpoint
echo "Testing models endpoint..."
kubectl exec -n ${NAMESPACE} deployment/vllm -- curl -f http://${HOST_IP}:8000/v1/models

# Test simple completion
echo "Testing completion endpoint..."
kubectl exec -n ${NAMESPACE} deployment/vllm -- curl -X POST http://${HOST_IP}:8000/v1/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "mistralai/Mixtral-8x7B-Instruct-v0.1",
    "prompt": "Hello, how are you?",
    "max_tokens": 50,
    "temperature": 0.1
  }'

echo "Basic tests completed successfully!"

# Check GPU utilization
echo "Checking GPU utilization..."
kubectl exec -n ${NAMESPACE} deployment/vllm -- nvidia-smi

echo "All tests passed!"