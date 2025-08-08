#! /bin/bash
# Copyright (C) 2024-2025 Intel Corporation
# SPDX-License-Identifier: Apache-2.0
 
set -e
set -o pipefail
 
# Function to handle errors
error_handler() {
    local error_code="$?"
    local error_command="$BASH_COMMAND"
    printf '%s\n' "Error in command: '$error_command' with exit code $error_code" >&2
    exit "$error_code"
}
 
# Trap all error signals and runs the aboves error handler
trap 'error_handler' ERR
 
NAMESPACE=chatqa
CLIENT_POD=""
accessUrl=""
 
POD_EXISTS=$(kubectl get pod -n $NAMESPACE -l app=client-test -o jsonpath={.items..metadata.name})
 
if [ -z "$POD_EXISTS" ]; then
    kubectl apply -f client_test/client-test.yaml -n $NAMESPACE
fi
 
kubectl wait --for=condition=available --timeout=300s deployment/client-test -n $NAMESPACE
 
export CLIENT_POD=$(kubectl get pod -n $NAMESPACE -l app=client-test -o jsonpath={.items..metadata.name})
 
# Check if GMC resources exist before trying to get accessUrl
GMC_EXISTS=$(kubectl get gmc -n $NAMESPACE -o jsonpath='{.items}' 2>/dev/null || echo "")
 
if [ -z "$GMC_EXISTS" ] || [ "$GMC_EXISTS" == "[]" ]; then
    echo "No GMC resources found in namespace $NAMESPACE"
    echo "Available GMC resources across all namespaces:"
    kubectl get gmc --all-namespaces || echo "No GMC resources found in any namespace"
    echo "Please check if the GMC resource is deployed or use a different method to get the access URL"
    exit 1
fi
 
export accessUrl=$(kubectl get gmc -n $NAMESPACE -o jsonpath="{.items[?(@.metadata.name=='$NAMESPACE')].status.accessUrl}")
 
# Check if accessUrl was successfully retrieved
if [ -z "$accessUrl" ]; then
    echo "Failed to retrieve accessUrl from GMC resource"
    echo "Available GMC resources in $NAMESPACE:"
    kubectl get gmc -n $NAMESPACE
    exit 1
fi
 
JSON_PAYLOAD='{
    "text": "What is AVX512?"
}'
 
echo "Connecting to the server through the pod $CLIENT_POD using URL $accessUrl..."
 
kubectl exec "$CLIENT_POD" -n $NAMESPACE -- \
    curl --no-buffer -s $accessUrl -X POST -d "$JSON_PAYLOAD" -H 'Content-Type: application/json'
 
test_return_code=$?
 
# !TODO returns 0 if curl succeed, but anwer was not proper
if [ $test_return_code -eq 0 ]; then
    echo "Test finished successfully"
else
    echo "Test failed with return code:$test_return_code"
fi
