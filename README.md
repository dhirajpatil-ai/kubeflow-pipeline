# Kubeflow Pipelines on Minikube (`v2.18.3`)

Self-contained Kustomize manifests and deployment automation for running **Kubeflow Pipelines v2.18.3** locally on Minikube without relying on remote GitHub manifest URLs.

## What This Repository Fixes

Deploying the upstream `env/dev` manifests directly on Minikube causes pod startup failures due to probe mismatches and missing secret keys. The custom overlay at `pipelines/manifests/kustomize/env/dev-local` resolves these issues before pods are created:

- **`ml-pipeline` Startup & Health Probes:** Switches `startupProbe`, `livenessProbe`, and `readinessProbe` to `tcpSocket` on port `8888` to prevent HTTP `404` restart loops on `/apis/v1beta1/healthz`.
- **`ml-pipeline-ui` Health Probes:** Updates `livenessProbe` and `readinessProbe` paths from `/apis/v1beta1/healthz` to `/` on port `3000`.
- **`ml-pipeline-ui` Signing Secret:** Pre-populates `signing-secret` in `ml-pipeline-ui-tensorboard-proxy` so the UI pod avoids `CreateContainerConfigError`.

## Repository Structure

```text
.
├── deploy-local.sh                                         # One-command deployment script
├── README.md                                               # Setup and usage guide
└── pipelines/
    └── manifests/
        └── kustomize/
            ├── cluster-scoped-resources/                   # Namespaces, CRDs, and cluster roles
            └── env/
                ├── dev/                                    # Upstream v2.18.3 base manifests
                └── dev-local/
                    └── kustomization.yaml                  # Custom Minikube overlay patches
```

## Prerequisites

- **Minikube** started with at least 6 GB RAM and 4 CPUs
- **kubectl** configured to point to your Minikube cluster

## Quick Start

### 1. Start Minikube

```bash
minikube start --driver=docker --memory=5800 --cpus=4 -n kubeflow-pipeline
```

### 2. Deploy Kubeflow Pipelines

```bash
chmod +x deploy-local.sh
./deploy-local.sh
```

### 3. Wait for All Pods to Become Ready

```bash
kubectl get pods -n kubeflow -w
```

Wait until all pods in the `kubeflow` namespace show `1/1 Running` (initial image pulls for MySQL and SeaweedFS may take a few minutes on a fresh cluster). Approximately 20 to 30 minutes required to ready all pods

### 4. Access the Kubeflow Pipelines Dashboard

Forward local port `8080` to the `ml-pipeline-ui` service and keep the terminal open:

```bash
kubectl port-forward -n kubeflow svc/ml-pipeline-ui 8080:80
```

Open [http://localhost:8080](http://localhost:8080) in your browser.

## Resetting the Cluster

To wipe the cluster and redeploy cleanly from scratch:

```bash
minikube delete
minikube start --driver=docker --memory=6144 --cpus=4 -n kubeflow-pipeline
./deploy-local.sh
```
