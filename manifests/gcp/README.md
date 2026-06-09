# Google Cloud Run deployment

Primary deployment path for DEEPSEEK_V4CODY.

## Prerequisites

- GCP project with billing enabled
- APIs enabled: **Cloud Run**, **Artifact Registry**, **IAM Credentials**, **Cloud Build** (if using source deploy)
- `gcloud` CLI installed locally (optional, for manual deploys)

## Automated setup (recommended)

After `gcloud auth login` and `gh auth login`:

```powershell
cd C:\Users\Sunwa\Deepseek_V4Cody
.\scripts\setup-gcp-github.ps1 -ProjectId "YOUR_GCP_PROJECT_ID"
```

This enables APIs, creates the deploy service account, configures Workload Identity Federation for GitHub Actions, and sets repository secrets/variables.

Then re-run the failed workflow: **Actions → Deploy to Cloud Run → Re-run all jobs**.

## One-time GCP setup (manual)

### 1. Create project and set defaults

```bash
gcloud projects create YOUR_PROJECT_ID --name="DEEPSEEK V4CODY"
gcloud config set project YOUR_PROJECT_ID
```

### 2. Enable APIs

```bash
gcloud services enable run.googleapis.com \
  artifactregistry.googleapis.com \
  iamcredentials.googleapis.com \
  cloudbuild.googleapis.com
```

### 3. Create a deploy service account

```bash
gcloud iam service-accounts create github-deploy \
  --display-name="GitHub Actions Cloud Run deploy"

gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-deploy@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/run.admin"

gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-deploy@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/iam.serviceAccountUser"

gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:github-deploy@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/artifactregistry.writer"
```

### 4. Workload Identity Federation (GitHub → GCP)

Follow [Google's guide](https://github.com/google-github-actions/auth#setting-up-workload-identity-federation) to connect your GitHub repo `3am-axonlogics-ai/DEEPSEEK_V4CODY` to the service account.

You will obtain:

- `GCP_WORKLOAD_IDENTITY_PROVIDER` — full provider resource name
- `GCP_SERVICE_ACCOUNT` — e.g. `github-deploy@YOUR_PROJECT_ID.iam.gserviceaccount.com`

## GitHub configuration

### Repository secrets

| Secret | Example |
|--------|---------|
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | `projects/123/locations/global/workloadIdentityPools/.../providers/...` |
| `GCP_SERVICE_ACCOUNT` | `github-deploy@my-project.iam.gserviceaccount.com` |

### Repository variables (optional)

| Variable | Default |
|----------|---------|
| `GCP_REGION` | `us-central1` |
| `GCP_SERVICE` | `deepseek-v4cody` |

## Manual deploy (local test)

```bash
gcloud run deploy deepseek-v4cody \
  --source . \
  --region us-central1 \
  --allow-unauthenticated
```

## Secrets at runtime

Store DeepSeek API keys in **Secret Manager**, then mount into Cloud Run:

```bash
gcloud secrets create deepseek-api-key --data-file=-
gcloud run services update deepseek-v4cody \
  --region us-central1 \
  --set-secrets=DEEPSEEK_API_KEY=deepseek-api-key:latest
```

Do not commit API keys to git.

## CI workflow

[`.github/workflows/deploy-cloud-run.yml`](../../.github/workflows/deploy-cloud-run.yml) runs `npm test` then deploys on push to `main`.
