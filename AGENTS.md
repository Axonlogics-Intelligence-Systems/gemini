# AGENTS.md

## Repository layout

- `src/` — Node.js HTTP service (Express)
- `blobs/` — artifact metadata and configs (large binaries stay out of git)
- `manifests/gcp/` — Google Cloud Run deployment setup
- `.github/workflows/deploy-cloud-run.yml` — CI test + deploy to Cloud Run on `main`

## Commands

| Command | Purpose |
|---------|---------|
| `npm ci` | Install dependencies |
| `npm run build` | Syntax-check `src/server.js` |
| `npm test` | Run Node test runner |
| `npm start` | Production server (port `PORT` or 8080) |
| `npm run dev` | Local dev with `--watch` |

## Local run

```powershell
cd C:\Users\Sunwa\Deepseek_V4Cody
npm ci
npm run dev
```

- Health: http://localhost:8080/health
- Root: http://localhost:8080/

## Environment variables

| Variable | Required | Notes |
|----------|----------|-------|
| `PORT` | No | Default `8080` (Cloud Run sets this) |
| `DEEPSEEK_API_KEY` | Later | Add when DeepSeek proxy is implemented; use Secret Manager on GCP |

## GCP deployment (primary)

See [manifests/gcp/README.md](manifests/gcp/README.md).

GitHub secrets: `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`

Optional repo variables: `GCP_REGION`, `GCP_SERVICE`

## Prerequisites

| Tool | Version |
|------|---------|
| Node.js | 20.x LTS |
| npm | 10+ |
| Docker | For local container builds (optional) |
| gcloud | For manual Cloud Run deploys (optional) |
