
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$EnvFile = Join-Path $ProjectRoot ".env"

Write-Host "Deploying StreamX..." -ForegroundColor Cyan

# Validate environment file
if (-not (Test-Path $EnvFile)) {
    throw ".env file not found at $EnvFile"
}

# Create namespace if needed
kubectl create namespace hotstar --dry-run=client -o yaml |
    kubectl apply -f -

if ($LASTEXITCODE -ne 0) {
    throw "Failed to create namespace"
}

# Create or update Kubernetes Secret from .env
kubectl create secret generic hotstar-secret `
    --namespace hotstar `
    --from-env-file="$EnvFile" `
    --dry-run=client -o yaml |
    kubectl apply -f -

if ($LASTEXITCODE -ne 0) {
    throw "Failed to create hotstar-secret"
}

Write-Host "Kubernetes Secret created." -ForegroundColor Green

# Deploy StreamX through Helm
helm upgrade --install hotstar `
    (Join-Path $ProjectRoot "helm\streamx") `
    --namespace hotstar `
    --values (Join-Path $ProjectRoot "helm\streamx\values.yaml")

if ($LASTEXITCODE -ne 0) {
    throw "Helm deployment failed"
}

Write-Host "StreamX deployment submitted." -ForegroundColor Green

kubectl get pods -n hotstar
