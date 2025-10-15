# Kubernetes Deployment Guide

## Prerequisites

Before deploying to Kubernetes, ensure you have:
- Kubernetes cluster running (Docker Desktop with Kubernetes enabled, Minikube, or cloud provider)
- kubectl installed and configured
- Docker image built and available
- Basic understanding of Kubernetes concepts

## Step 1: Verify Kubernetes Installation

```powershell
# Check kubectl version
kubectl version --client

# Check cluster info
kubectl cluster-info

# Check nodes
kubectl get nodes

# Check if Docker Desktop Kubernetes is running
kubectl config get-contexts
```

## Step 2: Enable Kubernetes in Docker Desktop (Windows)

1. Open Docker Desktop
2. Go to Settings → Kubernetes
3. Check "Enable Kubernetes"
4. Click "Apply & Restart"
5. Wait for Kubernetes to start (green indicator)

## Step 3: Create Namespace

```powershell
# Create a namespace for the application
kubectl create namespace blockchain-viewer

# Set as default namespace
kubectl config set-context --current --namespace=blockchain-viewer

# Verify namespace
kubectl get namespaces
```

## Step 4: Create Kubernetes Secrets

```powershell
# Create secret for Web3 provider URL
kubectl create secret generic web3-secrets `
  --from-literal=provider-url='https://ethereum-rpc.publicnode.com' `
  -n blockchain-viewer

# Create secret for Redis password (optional for development)
kubectl create secret generic redis-secrets `
  --from-literal=redis-password='' `
  -n blockchain-viewer

# Verify secrets
kubectl get secrets -n blockchain-viewer
```

## Step 5: Apply ConfigMap

```powershell
# Apply the ConfigMap
kubectl apply -f k8s/configmap.yaml -n blockchain-viewer

# Verify ConfigMap
kubectl get configmap -n blockchain-viewer
kubectl describe configmap blockchain-viewer-config -n blockchain-viewer
```

## Step 6: Apply Persistent Volume Claim

```powershell
# Apply PVC for data persistence
kubectl apply -f k8s/pvc.yaml -n blockchain-viewer

# Verify PVC
kubectl get pvc -n blockchain-viewer
```

## Step 7: Deploy Redis

```powershell
# Create Redis deployment and service
kubectl apply -f - <<EOF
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
EOF

# Verify Redis deployment
kubectl get pods -n blockchain-viewer -l app=redis
kubectl get svc -n blockchain-viewer redis
```

## Step 8: Load Docker Image to Kubernetes

For Docker Desktop Kubernetes:
```powershell
# Image is already available since Docker Desktop shares images
docker images | Select-String "blockchain-viewer"
```

For Minikube:
```powershell
# Load image to Minikube
minikube image load blockchain-viewer:latest
```

For cloud Kubernetes (push to registry):
```powershell
# Tag image
docker tag blockchain-viewer:latest <your-registry>/blockchain-viewer:latest

# Push to registry
docker push <your-registry>/blockchain-viewer:latest
```

## Step 9: Update Deployment Image

Before applying deployment, ensure the image is set correctly in `k8s/deployment.yaml`:

```yaml
# For local Docker Desktop
image: blockchain-viewer:latest
imagePullPolicy: Never

# For registry
image: <your-registry>/blockchain-viewer:latest
imagePullPolicy: Always
```

## Step 10: Apply Deployment

```powershell
# Apply the deployment
kubectl apply -f k8s/deployment.yaml -n blockchain-viewer

# Watch pods starting
kubectl get pods -n blockchain-viewer -w

# Check pod status
kubectl get pods -n blockchain-viewer

# Check deployment status
kubectl get deployments -n blockchain-viewer
```

## Step 11: Apply Service

```powershell
# Apply the service
kubectl apply -f k8s/service.yaml -n blockchain-viewer

# Verify service
kubectl get svc -n blockchain-viewer
```

## Step 12: Apply Horizontal Pod Autoscaler (Optional)

```powershell
# Apply HPA
kubectl apply -f k8s/hpa.yaml -n blockchain-viewer

# Verify HPA
kubectl get hpa -n blockchain-viewer
```

## Step 13: Access the Application

### For LoadBalancer Service:
```powershell
# Get external IP (may take a few minutes)
kubectl get svc blockchain-viewer-service -n blockchain-viewer

# Access via browser
# http://<EXTERNAL-IP>:3001
```

### For NodePort Service:
```powershell
# Get node port
kubectl get svc blockchain-viewer-service -n blockchain-viewer

# Access via browser (Docker Desktop)
# http://localhost:<NODE-PORT>
```

### For Port Forwarding (Development):
```powershell
# Forward local port to pod
kubectl port-forward svc/blockchain-viewer-service 3001:3001 -n blockchain-viewer

# Access via browser
# http://localhost:3001
```

## Step 14: Monitor and Debug

```powershell
# View pod logs
kubectl logs -f deployment/blockchain-viewer -n blockchain-viewer

# Describe pod for troubleshooting
kubectl describe pod <pod-name> -n blockchain-viewer

# Execute command in pod
kubectl exec -it <pod-name> -n blockchain-viewer -- sh

# View events
kubectl get events -n blockchain-viewer --sort-by='.lastTimestamp'

# Check resource usage
kubectl top pods -n blockchain-viewer
kubectl top nodes
```

## Kubernetes Commands Cheat Sheet

```powershell
# Get all resources
kubectl get all -n blockchain-viewer

# Get detailed pod info
kubectl describe pod <pod-name> -n blockchain-viewer

# View logs (last 100 lines)
kubectl logs --tail=100 <pod-name> -n blockchain-viewer

# View logs for all pods in deployment
kubectl logs -l app=blockchain-viewer -n blockchain-viewer

# Scale deployment
kubectl scale deployment blockchain-viewer --replicas=3 -n blockchain-viewer

# Update image
kubectl set image deployment/blockchain-viewer blockchain-viewer=blockchain-viewer:v2 -n blockchain-viewer

# Rollback deployment
kubectl rollout undo deployment/blockchain-viewer -n blockchain-viewer

# Check rollout status
kubectl rollout status deployment/blockchain-viewer -n blockchain-viewer

# Delete deployment
kubectl delete deployment blockchain-viewer -n blockchain-viewer

# Delete all resources in namespace
kubectl delete all --all -n blockchain-viewer
```

## Troubleshooting

### Pods not starting (ImagePullBackOff)
```powershell
# Check image name and pull policy
kubectl describe pod <pod-name> -n blockchain-viewer

# For local images, ensure imagePullPolicy: Never
```

### Pods crashing (CrashLoopBackOff)
```powershell
# Check logs
kubectl logs <pod-name> -n blockchain-viewer

# Check previous logs
kubectl logs <pod-name> -n blockchain-viewer --previous
```

### Can't connect to Redis
```powershell
# Check Redis pod
kubectl get pods -n blockchain-viewer -l app=redis

# Check Redis service
kubectl get svc redis -n blockchain-viewer

# Test connectivity
kubectl exec -it <app-pod-name> -n blockchain-viewer -- ping redis
```

### ConfigMap/Secret not loading
```powershell
# Verify ConfigMap
kubectl get configmap -n blockchain-viewer
kubectl describe configmap blockchain-viewer-config -n blockchain-viewer

# Verify Secrets
kubectl get secrets -n blockchain-viewer
kubectl describe secret web3-secrets -n blockchain-viewer
```

## Update Deployment

```powershell
# After making changes to YAML files
kubectl apply -f k8s/ -n blockchain-viewer

# Force recreate pods
kubectl rollout restart deployment/blockchain-viewer -n blockchain-viewer
```

## Clean Up

```powershell
# Delete all resources
kubectl delete -f k8s/ -n blockchain-viewer

# Delete namespace
kubectl delete namespace blockchain-viewer

# Or delete everything at once
kubectl delete all,configmap,secret,pvc --all -n blockchain-viewer
```

## Production Considerations

1. **Image Registry**: Push images to a proper registry (Docker Hub, AWS ECR, GCR, Azure ACR)
2. **Secrets Management**: Use external secret managers (AWS Secrets Manager, Azure Key Vault, HashiCorp Vault)
3. **Monitoring**: Set up Prometheus and Grafana for monitoring
4. **Logging**: Use ELK/EFK stack or cloud logging solutions
5. **Ingress**: Set up Ingress controller for proper routing and SSL/TLS
6. **Resource Limits**: Fine-tune resource requests and limits
7. **Health Checks**: Implement proper liveness and readiness probes
8. **Backup**: Regular backup of PersistentVolumes

## Next Steps

After successful Kubernetes deployment:
- [Set up Ingress for SSL/TLS](./DEPLOYMENT.md)
- [Configure monitoring with Prometheus](./DEPLOYMENT.md)
- [Implement CI/CD pipeline](./DEPLOYMENT.md)
