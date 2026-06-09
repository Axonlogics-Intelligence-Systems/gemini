# DEEPSEEK_V4CODY

DeepSeek V4 integration project for Axon Logics (`3am-axonlogics-ai`).

## Repository structure

```
DEEPSEEK_V4CODY/
├── src/            # Node.js HTTP service
├── test/           # Node test runner tests
├── blobs/          # Artifact metadata, configs, prompts
├── manifests/
│   └── gcp/        # Google Cloud Run setup guide
├── Dockerfile      # Cloud Run container image
├── .github/        # CI/CD workflows
├── AGENTS.md       # Cursor agent setup notes
└── README.md
```

## Quick start (local)

```powershell
gh repo clone 3am-axonlogics-ai/DEEPSEEK_V4CODY
cd Deepseek_V4Cody
npm ci
npm run dev
```

Open http://localhost:8080/health — expect `{"status":"ok",...}`.

See [AGENTS.md](AGENTS.md) for commands and environment variables.

## Deployment (Google Cloud Run)

**Primary path.** CI deploys on push to `main` via [`.github/workflows/deploy-cloud-run.yml`](.github/workflows/deploy-cloud-run.yml).

One-time setup: [manifests/gcp/README.md](manifests/gcp/README.md)

- GitHub secrets: `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`
- Optional variables: `GCP_REGION`, `GCP_SERVICE`

## Legacy Azure

[`.github/workflows/azure-webapps-node.yml`](.github/workflows/azure-webapps-node.yml) is manual-only (`workflow_dispatch`). Use GCP unless you explicitly need App Service.

## Artifacts

Model weights and large files belong in object storage (GCS or a model registry). Track references under [blobs/](blobs/README.md).
