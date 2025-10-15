# Kubernetes Automated Deployment Script
# This script will automatically deploy the application once Kubernetes is enabled

Write-Host "`n🚀 Blockchain Transaction Viewer - Kubernetes Deployment Script`n" -ForegroundColor Cyan

# Function to check if Kubernetes is running
function Test-KubernetesRunning {
    try {
        $null = kubectl cluster-info 2>&1
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

# Step 1: Verify Kubernetes is running
Write-Host "Step 1: Verifying Kubernetes is running..." -ForegroundColor Yellow
if (-not (Test-KubernetesRunning)) {
    Write-Host "❌ ERROR: Kubernetes is not running!" -ForegroundColor Red
    Write-Host "`nPlease enable Kubernetes in Docker Desktop:" -ForegroundColor Red
    Write-Host "  1. Open Docker Desktop" -ForegroundColor White
    Write-Host "  2. Settings → Kubernetes" -ForegroundColor White
    Write-Host "  3. Enable Kubernetes → Apply & Restart" -ForegroundColor White
    Write-Host "  4. Wait for green indicator" -ForegroundColor White
    Write-Host "`nSee ENABLE_KUBERNETES_GUIDE.md for detailed instructions.`n" -ForegroundColor Yellow
    exit 1
}
Write-Host "✅ Kubernetes is running`n" -ForegroundColor Green

# Step 2: Create namespace
Write-Host "Step 2: Creating namespace 'blockchain-viewer'..." -ForegroundColor Yellow
kubectl create namespace blockchain-viewer 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Namespace created`n" -ForegroundColor Green
} else {
    Write-Host "ℹ️  Namespace already exists`n" -ForegroundColor Cyan
}

# Step 3: Set default namespace
Write-Host "Step 3: Setting default namespace..." -ForegroundColor Yellow
kubectl config set-context --current --namespace=blockchain-viewer
Write-Host "✅ Default namespace set to blockchain-viewer`n" -ForegroundColor Green

# Step 4: Create secrets
Write-Host "Step 4: Creating secrets..." -ForegroundColor Yellow
kubectl create secret generic web3-secrets `
    --from-literal=provider-url='https://ethereum-rpc.publicnode.com' `
    -n blockchain-viewer 2>$null
    
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Web3 secrets created`n" -ForegroundColor Green
} else {
    Write-Host "ℹ️  Secrets already exist`n" -ForegroundColor Cyan
}

# Step 5: Deploy Redis
Write-Host "Step 5: Deploying Redis..." -ForegroundColor Yellow
@"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
  namespace: blockchain-viewer
spec:
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
      - name: redis
        image: redis:7-alpine
        ports:
        - containerPort: 6379
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "200m"
---
apiVersion: v1
kind: Service
metadata:
  name: redis
  namespace: blockchain-viewer
spec:
  selector:
    app: redis
  ports:
  - port: 6379
    targetPort: 6379
  type: ClusterIP
"@ | kubectl apply -f - -n blockchain-viewer

Write-Host "✅ Redis deployed`n" -ForegroundColor Green

# Step 6: Apply ConfigMap
Write-Host "Step 6: Applying ConfigMap..." -ForegroundColor Yellow
if (Test-Path "k8s/configmap.yaml") {
    kubectl apply -f k8s/configmap.yaml -n blockchain-viewer
    Write-Host "✅ ConfigMap applied`n" -ForegroundColor Green
} else {
    Write-Host "⚠️  ConfigMap file not found, skipping`n" -ForegroundColor Yellow
}

# Step 7: Apply PVC
Write-Host "Step 7: Applying Persistent Volume Claim..." -ForegroundColor Yellow
if (Test-Path "k8s/pvc.yaml") {
    kubectl apply -f k8s/pvc.yaml -n blockchain-viewer
    Write-Host "✅ PVC applied`n" -ForegroundColor Green
} else {
    Write-Host "⚠️  PVC file not found, skipping`n" -ForegroundColor Yellow
}

# Step 8: Update deployment image reference
Write-Host "Step 8: Checking deployment configuration..." -ForegroundColor Yellow
if (Test-Path "k8s/deployment.yaml") {
    # Read deployment file and check image settings
    $deploymentContent = Get-Content "k8s/deployment.yaml" -Raw
    
    # Ensure it uses local image
    if ($deploymentContent -notmatch "imagePullPolicy:\s*Never") {
        Write-Host "ℹ️  Updating deployment to use local image..." -ForegroundColor Cyan
        $deploymentContent = $deploymentContent -replace "imagePullPolicy:\s*\w+", "imagePullPolicy: Never"
        $deploymentContent = $deploymentContent -replace "image:\s*blockchain-viewer:\w+", "image: blockchain-viewer:latest"
        Set-Content "k8s/deployment.yaml" -Value $deploymentContent
    }
    Write-Host "✅ Deployment configuration ready`n" -ForegroundColor Green
}

# Step 9: Apply Deployment
Write-Host "Step 9: Deploying application..." -ForegroundColor Yellow
if (Test-Path "k8s/deployment.yaml") {
    kubectl apply -f k8s/deployment.yaml -n blockchain-viewer
    Write-Host "✅ Application deployment applied`n" -ForegroundColor Green
} else {
    Write-Host "❌ Deployment file not found!" -ForegroundColor Red
    exit 1
}

# Step 10: Apply Service
Write-Host "Step 10: Creating service..." -ForegroundColor Yellow
if (Test-Path "k8s/service.yaml") {
    kubectl apply -f k8s/service.yaml -n blockchain-viewer
    Write-Host "✅ Service created`n" -ForegroundColor Green
} else {
    Write-Host "⚠️  Service file not found, skipping`n" -ForegroundColor Yellow
}

# Step 11: Apply HPA (optional)
Write-Host "Step 11: Applying Horizontal Pod Autoscaler (optional)..." -ForegroundColor Yellow
if (Test-Path "k8s/hpa.yaml") {
    kubectl apply -f k8s/hpa.yaml -n blockchain-viewer 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ HPA applied`n" -ForegroundColor Green
    } else {
        Write-Host "ℹ️  HPA requires metrics-server, skipping`n" -ForegroundColor Cyan
    }
} else {
    Write-Host "ℹ️  HPA file not found, skipping`n" -ForegroundColor Cyan
}

# Step 12: Wait for pods to be ready
Write-Host "Step 12: Waiting for pods to be ready..." -ForegroundColor Yellow
Write-Host "This may take 30-60 seconds...`n" -ForegroundColor Cyan

$maxWait = 120
$elapsed = 0
$interval = 5

while ($elapsed -lt $maxWait) {
    $pods = kubectl get pods -n blockchain-viewer --no-headers 2>$null
    $runningPods = ($pods | Select-String "Running").Count
    $totalPods = ($pods | Measure-Object).Count
    
    Write-Host "  Pods: $runningPods/$totalPods running..." -ForegroundColor Cyan
    
    if ($runningPods -eq $totalPods -and $totalPods -gt 0) {
        Write-Host "✅ All pods are running!`n" -ForegroundColor Green
        break
    }
    
    Start-Sleep -Seconds $interval
    $elapsed += $interval
}

# Step 13: Show deployment status
Write-Host "`n📊 Deployment Status:" -ForegroundColor Cyan
Write-Host "==========================================`n" -ForegroundColor Cyan

Write-Host "Pods:" -ForegroundColor Yellow
kubectl get pods -n blockchain-viewer

Write-Host "`nServices:" -ForegroundColor Yellow
kubectl get svc -n blockchain-viewer

Write-Host "`nDeployments:" -ForegroundColor Yellow
kubectl get deployments -n blockchain-viewer

# Step 14: Port forwarding instructions
Write-Host "`n🌐 Access Your Application:" -ForegroundColor Cyan
Write-Host "==========================================`n" -ForegroundColor Cyan

$serviceName = "blockchain-viewer-service"
$serviceExists = kubectl get svc $serviceName -n blockchain-viewer 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "To access the application, run:" -ForegroundColor Green
    Write-Host "  kubectl port-forward svc/$serviceName 3001:3001 -n blockchain-viewer`n" -ForegroundColor White
    
    Write-Host "Then open in browser:" -ForegroundColor Green
    Write-Host "  http://localhost:3001`n" -ForegroundColor White
    
    Write-Host "Your API Key:" -ForegroundColor Green
    Write-Host "  btv_9fe0bdd8e0524640852cee435a5768c7`n" -ForegroundColor White
}

# Step 15: Quick commands
Write-Host "`n📝 Useful Commands:" -ForegroundColor Cyan
Write-Host "==========================================`n" -ForegroundColor Cyan
Write-Host "View logs:        kubectl logs -f deployment/blockchain-viewer -n blockchain-viewer" -ForegroundColor White
Write-Host "View pods:        kubectl get pods -n blockchain-viewer" -ForegroundColor White
Write-Host "Describe pod:     kubectl describe pod <pod-name> -n blockchain-viewer" -ForegroundColor White
Write-Host "Delete all:       kubectl delete namespace blockchain-viewer" -ForegroundColor White
Write-Host "Scale up:         kubectl scale deployment blockchain-viewer --replicas=3 -n blockchain-viewer`n" -ForegroundColor White

Write-Host "✅ Kubernetes Deployment Complete!`n" -ForegroundColor Green
