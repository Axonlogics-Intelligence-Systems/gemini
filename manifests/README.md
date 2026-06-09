# manifests

Deployment and infrastructure definitions for DEEPSEEK_V4CODY.

## Primary: Google Cloud Run

See **[gcp/README.md](gcp/README.md)** for Workload Identity Federation, GitHub secrets, and manual deploy commands.

CI workflow: [`.github/workflows/deploy-cloud-run.yml`](../.github/workflows/deploy-cloud-run.yml)

## Intended contents (future)

| Path | Purpose |
|------|---------|
| `gcp/` | Cloud Run setup (current) |
| `kubernetes/` | GKE / AI Runway ModelDeployment and service manifests |
| `azure/` | Legacy App Service notes (workflow is manual-only) |

## Kubernetes / AI Runway

When serving DeepSeek on AKS or GKE with GPUs, add manifests under `manifests/kubernetes/`.
