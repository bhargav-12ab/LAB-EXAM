# Deployment Guide

Complete guide for deploying the Blockchain Transaction Viewer to production.

## Table of Contents

1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Local Development](#local-development)
3. [Docker Deployment](#docker-deployment)
4. [Kubernetes Deployment](#kubernetes-deployment)
5. [Cloud Deployments](#cloud-deployments)
6. [Production Hardening](#production-hardening)
7. [Monitoring & Maintenance](#monitoring--maintenance)

## Pre-Deployment Checklist

Before deploying to production, ensure:

- [ ] All dependencies are updated
- [ ] Security audit completed (`npm audit`)
- [ ] Environment variables configured
- [ ] SSL/TLS certificates obtained
- [ ] Backup strategy in place
- [ ] Monitoring set up
- [ ] API keys generated
- [ ] Rate limits configured
- [ ] CORS origins restricted
- [ ] Logs configured
- [ ] Health checks tested

## Local Development

### Setup

```bash
# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env with your settings

# Start Redis
redis-server

# Generate API key
npm run generate-key

# Start development server
npm run dev
```

### Environment Variables (Development)

```env
NODE_ENV=development
PORT=3000
WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/YOUR_KEY
REDIS_HOST=localhost
REDIS_PORT=6379
LOG_LEVEL=debug
ENABLE_CACHE=true
```

## Docker Deployment

### Single Container

#### 1. Build Image

```bash
docker build -t blockchain-viewer:latest .
```

#### 2. Run Container

```bash
# Start Redis first
docker run -d --name blockchain-redis \
  -p 6379:6379 \
  redis:7-alpine

# Run application
docker run -d \
  --name blockchain-viewer \
  -p 3000:3000 \
  --link blockchain-redis:redis \
  -e WEB3_PROVIDER_URL="https://mainnet.infura.io/v3/YOUR_KEY" \
  -e REDIS_HOST=redis \
  blockchain-viewer:latest
```

#### 3. Generate API Key

```bash
docker exec -it blockchain-viewer \
  node src/utils/quickGenerate.js "Production Key"
```

### Docker Compose (Recommended)

#### 1. Configure Environment

```bash
cp .env.example .env
# Edit .env
```

#### 2. Start Services

```bash
docker-compose up -d
```

#### 3. View Logs

```bash
docker-compose logs -f
```

#### 4. Scale Application

```bash
docker-compose up -d --scale app=3
```

#### 5. Stop Services

```bash
docker-compose down
```

### Production Docker Compose

Create `docker-compose.prod.yml`:

```yaml
version: '3.8'

services:
  app:
    image: blockchain-viewer:latest
    restart: always
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - REDIS_HOST=redis
    env_file:
      - .env.production
    depends_on:
      - redis
    healthcheck:
      test: ["CMD", "node", "-e", "require('http').get('http://localhost:3000/health')"]
      interval: 30s
      timeout: 10s
      retries: 3
    deploy:
      replicas: 3
      restart_policy:
        condition: on-failure
        delay: 5s
        max_attempts: 3
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 256M

  redis:
    image: redis:7-alpine
    restart: always
    command: redis-server --requirepass ${REDIS_PASSWORD}
    volumes:
      - redis-data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 3s
      retries: 3

  nginx:
    image: nginx:alpine
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - app

volumes:
  redis-data:
```

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (1.20+)
- kubectl configured
- Docker image pushed to registry

### Step 1: Push Image to Registry

```bash
# Tag image
docker tag blockchain-viewer:latest your-registry/blockchain-viewer:v1.0.0

# Push to registry
docker push your-registry/blockchain-viewer:v1.0.0
```

### Step 2: Update Kubernetes Manifests

Edit `k8s/deployment.yaml`:

```yaml
spec:
  template:
    spec:
      containers:
      - name: blockchain-viewer
        image: your-registry/blockchain-viewer:v1.0.0  # Update this
```

Edit `k8s/config.yaml` with your secrets:

```yaml
stringData:
  WEB3_PROVIDER_URL: "https://mainnet.infura.io/v3/YOUR_ACTUAL_KEY"
  REDIS_PASSWORD: "your_secure_redis_password"
```

### Step 3: Deploy to Kubernetes

```bash
# Create namespace
kubectl create namespace blockchain-viewer

# Apply configurations
kubectl apply -f k8s/pvc.yaml -n blockchain-viewer
kubectl apply -f k8s/config.yaml -n blockchain-viewer
kubectl apply -f k8s/redis.yaml -n blockchain-viewer
kubectl apply -f k8s/deployment.yaml -n blockchain-viewer
kubectl apply -f k8s/hpa.yaml -n blockchain-viewer
```

### Step 4: Verify Deployment

```bash
# Check pods
kubectl get pods -n blockchain-viewer

# Check services
kubectl get svc -n blockchain-viewer

# Check logs
kubectl logs -f deployment/blockchain-viewer-deployment -n blockchain-viewer
```

### Step 5: Access Application

```bash
# Get external IP
kubectl get svc blockchain-viewer-service -n blockchain-viewer

# Or port-forward for testing
kubectl port-forward svc/blockchain-viewer-service 3000:80 -n blockchain-viewer
```

### Step 6: Generate API Key

```bash
# Get pod name
kubectl get pods -n blockchain-viewer

# Generate key
kubectl exec -it <pod-name> -n blockchain-viewer -- \
  node src/utils/quickGenerate.js "Production Key"
```

### Kubernetes Production Best Practices

#### 1. Use Ingress for HTTPS

Create `k8s/ingress.yaml`:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: blockchain-viewer-ingress
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - blockchain.yourdomain.com
    secretName: blockchain-viewer-tls
  rules:
  - host: blockchain.yourdomain.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: blockchain-viewer-service
            port:
              number: 80
```

#### 2. Network Policies

Create `k8s/network-policy.yaml`:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: blockchain-viewer-network-policy
spec:
  podSelector:
    matchLabels:
      app: blockchain-viewer
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: nginx-ingress
    ports:
    - protocol: TCP
      port: 3000
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: redis
    ports:
    - protocol: TCP
      port: 6379
  - to:
    - namespaceSelector: {}
    ports:
    - protocol: TCP
      port: 443  # HTTPS for Web3 provider
```

## Cloud Deployments

### AWS ECS/Fargate

#### 1. Create ECR Repository

```bash
aws ecr create-repository --repository-name blockchain-viewer
```

#### 2. Push Image

```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin \
  123456789.dkr.ecr.us-east-1.amazonaws.com

# Tag and push
docker tag blockchain-viewer:latest \
  123456789.dkr.ecr.us-east-1.amazonaws.com/blockchain-viewer:latest
  
docker push 123456789.dkr.ecr.us-east-1.amazonaws.com/blockchain-viewer:latest
```

#### 3. Create Task Definition

See AWS console or use CLI to create ECS task definition.

### Google Cloud Run

```bash
# Build and push
gcloud builds submit --tag gcr.io/PROJECT-ID/blockchain-viewer

# Deploy
gcloud run deploy blockchain-viewer \
  --image gcr.io/PROJECT-ID/blockchain-viewer \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars NODE_ENV=production \
  --set-secrets WEB3_PROVIDER_URL=web3-url:latest
```

### Azure Container Instances

```bash
# Create resource group
az group create --name blockchain-viewer-rg --location eastus

# Create container
az container create \
  --resource-group blockchain-viewer-rg \
  --name blockchain-viewer \
  --image yourregistry/blockchain-viewer:latest \
  --dns-name-label blockchain-viewer \
  --ports 3000 \
  --environment-variables \
    NODE_ENV=production \
    REDIS_HOST=redis-host \
  --secure-environment-variables \
    WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/KEY
```

## Production Hardening

### 1. HTTPS/SSL Configuration

#### Nginx Reverse Proxy

`nginx.conf`:

```nginx
upstream blockchain_app {
    least_conn;
    server app:3000;
}

server {
    listen 80;
    server_name blockchain.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name blockchain.yourdomain.com;

    ssl_certificate /etc/nginx/ssl/cert.pem;
    ssl_certificate_key /etc/nginx/ssl/key.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    # Security headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    location / {
        proxy_pass http://blockchain_app;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

### 2. Environment Variables (Production)

```env
NODE_ENV=production
PORT=3000
HOST=0.0.0.0

WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/YOUR_KEY
BLOCKCHAIN_NETWORK=mainnet

REDIS_HOST=redis-cluster.internal
REDIS_PORT=6379
REDIS_PASSWORD=strong_password_here
REDIS_DB=0

RATE_LIMIT_WINDOW_MS=60000
RATE_LIMIT_MAX_REQUESTS=30
RATE_LIMIT_PER_IP=50

CACHE_TTL_SECONDS=300
ENABLE_CACHE=true

CORS_ORIGIN=https://yourdomain.com
TRUST_PROXY=true

LOG_LEVEL=info
```

### 3. Security Checklist

- [ ] Use HTTPS only
- [ ] Restrict CORS origins
- [ ] Set `TRUST_PROXY=true` behind reverse proxy
- [ ] Use strong Redis password
- [ ] Rotate API keys regularly
- [ ] Enable rate limiting
- [ ] Review security headers
- [ ] Update dependencies weekly
- [ ] Enable monitoring/alerting
- [ ] Regular security audits

## Monitoring & Maintenance

### Health Checks

```bash
# Application health
curl https://your-domain.com/health

# Expected response
{
  "status": "healthy",
  "timestamp": "2025-10-15T12:00:00.000Z",
  "uptime": 86400
}
```

### Logs

```bash
# Docker
docker logs -f blockchain-viewer

# Kubernetes
kubectl logs -f deployment/blockchain-viewer-deployment

# Local
tail -f logs/combined.log
```

### Monitoring Metrics

Key metrics to monitor:

- Request rate
- Error rate
- Response time
- Cache hit rate
- Rate limit violations
- API key usage
- Redis memory usage
- Container resource usage

### Backup Strategy

#### Redis Data

```bash
# Manual backup
docker exec blockchain-redis redis-cli SAVE

# Copy backup
docker cp blockchain-redis:/data/dump.rdb ./backup/

# Restore
docker cp ./backup/dump.rdb blockchain-redis:/data/
docker restart blockchain-redis
```

#### API Keys

```bash
# Backup API keys
cp data/api-keys.json backup/api-keys-$(date +%Y%m%d).json
```

### Update Procedure

1. **Test in staging environment**
2. **Backup current state**
3. **Pull latest changes**
4. **Update dependencies:** `npm update`
5. **Run security audit:** `npm audit`
6. **Rebuild image:** `docker build -t blockchain-viewer:v1.1.0 .`
7. **Rolling update:** `kubectl set image deployment/blockchain-viewer-deployment blockchain-viewer=your-registry/blockchain-viewer:v1.1.0`
8. **Monitor deployment**
9. **Rollback if needed:** `kubectl rollout undo deployment/blockchain-viewer-deployment`

### Troubleshooting Production

#### High Error Rate

```bash
# Check logs
kubectl logs deployment/blockchain-viewer-deployment --tail=100

# Check Web3 provider status
curl https://status.infura.io
```

#### High Memory Usage

```bash
# Check pod metrics
kubectl top pods

# Restart pods
kubectl rollout restart deployment/blockchain-viewer-deployment
```

#### Redis Connection Issues

```bash
# Test Redis connection
kubectl exec -it <pod-name> -- redis-cli -h redis-service ping

# Check Redis logs
kubectl logs deployment/redis-deployment
```

## Support

For deployment support:
- Documentation: See README.md
- Issues: GitHub Issues
- Email: devops@example.com

---

Last Updated: October 15, 2025
