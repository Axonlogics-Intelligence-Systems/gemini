# One-time GCP + GitHub setup for DEEPSEEK_V4CODY Cloud Run deploy.
# Prerequisites: gcloud CLI, gh CLI, billing on GCP project.
#
# Usage:
#   gcloud auth login
#   gh auth login
#   .\scripts\setup-gcp-github.ps1 -ProjectId "your-gcp-project-id"

param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectId,

    [string]$Region = "us-central1",
    [string]$ServiceName = "deepseek-v4cody",
    [string]$GitHubOrg = "3am-axonlogics-ai",
    [string]$GitHubRepo = "DEEPSEEK_V4CODY",
    [string]$PoolId = "github-pool",
    [string]$ProviderId = "github-provider",
    [string]$SaName = "github-deploy"
)

$ErrorActionPreference = "Stop"

function Require-Command($name) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
        throw "Missing command: $name"
    }
}

Require-Command gcloud
Require-Command gh

$ProjectNumber = (gcloud projects describe $ProjectId --format="value(projectNumber)")
$SaEmail = "$SaName@$ProjectId.iam.gserviceaccount.com"
$RepoFull = "$GitHubOrg/$GitHubRepo"

Write-Host "Project: $ProjectId ($ProjectNumber)"
Write-Host "Service account: $SaEmail"

gcloud config set project $ProjectId | Out-Null

Write-Host "Enabling APIs..."
gcloud services enable run.googleapis.com artifactregistry.googleapis.com `
    iamcredentials.googleapis.com cloudbuild.googleapis.com `
    sts.googleapis.com --quiet

if (-not (gcloud iam service-accounts describe $SaEmail 2>$null)) {
    gcloud iam service-accounts create $SaName `
        --display-name="GitHub Actions Cloud Run deploy"
}

foreach ($role in @("roles/run.admin", "roles/iam.serviceAccountUser", "roles/artifactregistry.writer", "roles/cloudbuild.builds.editor")) {
    gcloud projects add-iam-policy-binding $ProjectId `
        --member="serviceAccount:$SaEmail" `
        --role=$role `
        --quiet | Out-Null
}

Write-Host "Creating Workload Identity Federation..."
if (-not (gcloud iam workload-identity-pools describe $PoolId --location=global 2>$null)) {
    gcloud iam workload-identity-pools create $PoolId `
        --location=global `
        --display-name="GitHub Actions pool"
}

if (-not (gcloud iam workload-identity-pools providers describe $ProviderId `
        --workload-identity-pool=$PoolId --location=global 2>$null)) {
    gcloud iam workload-identity-pools providers create-oidc $ProviderId `
        --workload-identity-pool=$PoolId `
        --location=global `
        --display-name="GitHub provider" `
        --attribute-mapping="google.subject=assertion.sub,attribute.actor=assertion.actor,attribute.repository=assertion.repository" `
        --issuer-uri="https://token.actions.githubusercontent.com"
}

gcloud iam service-accounts add-iam-policy-binding $SaEmail `
    --role="roles/iam.workloadIdentityUser" `
    --member="principalSet://iam.googleapis.com/projects/$ProjectNumber/locations/global/workloadIdentityPools/$PoolId/attribute.repository/$RepoFull" `
    --quiet | Out-Null

$ProviderResource = "projects/$ProjectNumber/locations/global/workloadIdentityPools/$PoolId/providers/$ProviderId"

Write-Host "Setting GitHub secrets and variables..."
gh secret set GCP_WORKLOAD_IDENTITY_PROVIDER --body $ProviderResource --repo $RepoFull
gh secret set GCP_SERVICE_ACCOUNT --body $SaEmail --repo $RepoFull
gh variable set GCP_REGION --body $Region --repo $RepoFull
gh variable set GCP_SERVICE --body $ServiceName --repo $RepoFull

Write-Host ""
Write-Host "Done. Provider: $ProviderResource"
Write-Host "Next: push to main or run: gcloud run deploy $ServiceName --source . --region $Region --allow-unauthenticated"
