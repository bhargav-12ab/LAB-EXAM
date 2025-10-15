# Complete Deployment & Refactoring Sequence

This document provides a step-by-step sequence for deploying and refactoring the Blockchain Transaction Viewer.

---

## 🚀 SEQUENCE 1: DOCKER DEPLOYMENT (Estimated Time: 15-20 minutes)

### Prerequisites Check
```powershell
# Step 1.1: Verify Docker is installed and running
docker --version
docker-compose --version
docker ps

# If Docker is not installed:
# Download from: https://www.docker.com/products/docker-desktop
```

### Build and Test Locally
```powershell
# Step 1.2: Navigate to project directory
cd c:\Users\bharg\Downloads\ssel

# Step 1.3: Build Docker image
docker build -t blockchain-viewer:latest .

# Step 1.4: Verify image was created
docker images | Select-String "blockchain-viewer"

# Step 1.5: Test with Docker Compose
docker-compose up -d

# Step 1.6: Check containers are running
docker-compose ps

# Step 1.7: View logs
docker-compose logs -f

# Step 1.8: Test application
Start-Process "http://localhost:3001"

# Step 1.9: Stop containers
docker-compose down
```

### ✅ Success Criteria
- Docker image builds without errors
- Both containers (app + Redis) start successfully
- Application accessible at http://localhost:3001
- API endpoints respond correctly

**📖 Detailed Guide:** See [DOCKER_DEPLOYMENT.md](./DOCKER_DEPLOYMENT.md)

---

## ☸️ SEQUENCE 2: KUBERNETES DEPLOYMENT (Estimated Time: 30-40 minutes)

### Prerequisites Check
```powershell
# Step 2.1: Verify Kubernetes is available
kubectl version --client
kubectl cluster-info

# Enable Kubernetes in Docker Desktop if needed:
# Docker Desktop → Settings → Kubernetes → Enable Kubernetes
```

### Create Namespace and Secrets
```powershell
# Step 2.2: Create namespace
kubectl create namespace blockchain-viewer
kubectl config set-context --current --namespace=blockchain-viewer

# Step 2.3: Create secrets
kubectl create secret generic web3-secrets `
  --from-literal=provider-url='https://ethereum-rpc.publicnode.com' `
  -n blockchain-viewer

# Step 2.4: Verify secrets
kubectl get secrets -n blockchain-viewer
```

### Deploy Redis
```powershell
# Step 2.5: Create Redis deployment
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

# Step 2.6: Verify Redis is running
kubectl get pods -n blockchain-viewer -l app=redis
```

### Deploy Application
```powershell
# Step 2.7: Apply ConfigMap
kubectl apply -f k8s/configmap.yaml -n blockchain-viewer

# Step 2.8: Apply PVC
kubectl apply -f k8s/pvc.yaml -n blockchain-viewer

# Step 2.9: Apply Deployment
kubectl apply -f k8s/deployment.yaml -n blockchain-viewer

# Step 2.10: Apply Service
kubectl apply -f k8s/service.yaml -n blockchain-viewer

# Step 2.11: Apply HPA (optional)
kubectl apply -f k8s/hpa.yaml -n blockchain-viewer
```

### Verify and Access
```powershell
# Step 2.12: Check all pods are running
kubectl get pods -n blockchain-viewer

# Step 2.13: Check services
kubectl get svc -n blockchain-viewer

# Step 2.14: Port forward to access application
kubectl port-forward svc/blockchain-viewer-service 3001:3001 -n blockchain-viewer

# Step 2.15: Test application
Start-Process "http://localhost:3001"

# Step 2.16: View logs
kubectl logs -f deployment/blockchain-viewer -n blockchain-viewer
```

### ✅ Success Criteria
- All pods show status "Running"
- Services are created and have ClusterIP
- Application accessible via port-forward
- No errors in pod logs

**📖 Detailed Guide:** See [KUBERNETES_DEPLOYMENT.md](./KUBERNETES_DEPLOYMENT.md)

---

## 🔧 SEQUENCE 3: CODE REFACTORING (Estimated Time: 1-2 hours)

### Phase 3A: Environment Configuration

```powershell
# Step 3A.1: Create config directory
New-Item -ItemType Directory -Force -Path src/config

# Step 3A.2: Create config/index.js
# Copy content from REFACTORING_GUIDE.md → Phase 1

# Step 3A.3: Update server.js to use config
# Replace: const port = process.env.PORT || 3001
# With: const config = require('./config'); const port = config.server.port;

# Step 3A.4: Test configuration
npm start
# Verify: Should see "Configuration validated successfully" in logs
```

### Phase 3B: Error Handling

```powershell
# Step 3B.1: Create utils/errors.js
# Copy content from REFACTORING_GUIDE.md → Phase 2

# Step 3B.2: Update middleware/errorHandler.js
# Replace with new error handler from guide

# Step 3B.3: Update server.js
# Add: const { errorHandler, notFoundHandler } = require('./middleware/errorHandler');
# Replace existing error handling

# Step 3B.4: Update routes to use new error classes
# Example: throw new NotFoundError('Transaction');

# Step 3B.5: Test error handling
# Try invalid API request and verify error response format
```

### Phase 3C: Service Layer

```powershell
# Step 3C.1: Create services/BaseService.js
# Copy content from REFACTORING_GUIDE.md → Phase 3

# Step 3C.2: Refactor web3Service.js
# class Web3Service extends BaseService { ... }

# Step 3C.3: Refactor cacheService.js
# class CacheService extends BaseService { ... }

# Step 3C.4: Update service instantiation
# const web3Service = new Web3Service();

# Step 3C.5: Test services
npm start
# Verify: Services initialize and work correctly
```

### Phase 3D: Testing Infrastructure

```powershell
# Step 3D.1: Install testing dependencies
npm install --save-dev jest supertest @types/jest

# Step 3D.2: Create test directory
New-Item -ItemType Directory -Force -Path tests/unit
New-Item -ItemType Directory -Force -Path tests/integration

# Step 3D.3: Add Jest configuration to package.json
# Add "test": "jest" to scripts

# Step 3D.4: Create sample tests
# Copy from REFACTORING_GUIDE.md → Phase 4

# Step 3D.5: Run tests
npm test
```

### ✅ Success Criteria
- Configuration centralized and validated
- Consistent error handling across all endpoints
- Services properly structured and testable
- Tests pass successfully

**📖 Detailed Guide:** See [REFACTORING_GUIDE.md](./REFACTORING_GUIDE.md)

---

## 📋 COMPLETE CHECKLIST

### Docker Deployment
- [ ] Docker Desktop installed and running
- [ ] Docker image built successfully
- [ ] docker-compose.yml configured
- [ ] Containers running (app + Redis)
- [ ] Application accessible on localhost:3001
- [ ] Environment variables configured
- [ ] Volumes mounted correctly
- [ ] Logs showing no errors

### Kubernetes Deployment
- [ ] Kubernetes cluster running
- [ ] kubectl configured
- [ ] Namespace created
- [ ] Secrets created
- [ ] ConfigMap applied
- [ ] PVC created
- [ ] Redis deployed and running
- [ ] Application deployed and running
- [ ] Service created
- [ ] HPA configured (optional)
- [ ] Application accessible
- [ ] Monitoring set up (optional)

### Refactoring
- [ ] Config module created and validated
- [ ] Error classes implemented
- [ ] Error handler updated
- [ ] BaseService created
- [ ] Services refactored to use BaseService
- [ ] All services using config module
- [ ] Testing framework installed
- [ ] Unit tests written
- [ ] All tests passing
- [ ] Documentation updated

---

## 🎯 QUICK START (Choose One Path)

### Path A: Docker Only (Fastest)
```powershell
cd c:\Users\bharg\Downloads\ssel
docker-compose up -d
Start-Process "http://localhost:3001"
```

### Path B: Kubernetes Only
```powershell
cd c:\Users\bharg\Downloads\ssel
kubectl create namespace blockchain-viewer
kubectl apply -f k8s/ -n blockchain-viewer
kubectl port-forward svc/blockchain-viewer-service 3001:3001 -n blockchain-viewer
```

### Path C: Full Sequence (Recommended for Production)
1. Complete Docker Deployment (SEQUENCE 1)
2. Complete Kubernetes Deployment (SEQUENCE 2)
3. Complete Code Refactoring (SEQUENCE 3)

---

## 📞 TROUBLESHOOTING

### Docker Issues
```powershell
# Containers won't start
docker-compose logs

# Port already in use
netstat -ano | findstr :3001
Stop-Process -Id <PID> -Force

# Image build fails
docker build -t blockchain-viewer:latest . --no-cache
```

### Kubernetes Issues
```powershell
# Pods not running
kubectl get pods -n blockchain-viewer
kubectl describe pod <pod-name> -n blockchain-viewer
kubectl logs <pod-name> -n blockchain-viewer

# Service not accessible
kubectl get svc -n blockchain-viewer
kubectl port-forward svc/blockchain-viewer-service 3001:3001 -n blockchain-viewer
```

### Application Issues
```powershell
# Check logs
docker-compose logs -f  # Docker
kubectl logs -f deployment/blockchain-viewer -n blockchain-viewer  # Kubernetes

# Verify environment variables
docker exec blockchain-viewer-app env  # Docker
kubectl exec <pod-name> -n blockchain-viewer -- env  # Kubernetes
```

---

## 🎓 LEARNING RESOURCES

- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Jest Testing Framework](https://jestjs.io/)

---

## ✅ VERIFICATION COMMANDS

### Verify Docker Deployment
```powershell
docker ps | Select-String "blockchain-viewer"
curl http://localhost:3001/api/health
```

### Verify Kubernetes Deployment
```powershell
kubectl get all -n blockchain-viewer
kubectl top pods -n blockchain-viewer
```

### Verify Refactoring
```powershell
npm test
npm start
# Check logs for "Configuration validated successfully"
```

---

**Ready to start? Begin with SEQUENCE 1: Docker Deployment** 🚀
