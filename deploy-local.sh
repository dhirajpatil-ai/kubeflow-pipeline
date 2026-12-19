#!/usr/bin/env bash
set -e

REPO_DIR="/e/Projects/kubeflow_pipeline/pipelines"

echo "1. Applying local cluster-scoped resources..."
kubectl apply -k "$REPO_DIR/manifests/kustomize/cluster-scoped-resources"

echo "2. Waiting for Applications CRD..."
kubectl wait --for condition=established --timeout=60s crd/applications.app.k8s.io

echo "3. Applying local dev-local overlay..."
kubectl apply -k "$REPO_DIR/manifests/kustomize/env/dev-local"

echo "Deployment triggered. Run 'kubectl get pods -n kubeflow -w' to monitor startup."
