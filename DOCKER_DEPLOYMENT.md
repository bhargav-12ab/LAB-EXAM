# Docker Deployment Guide

## Prerequisites

Before starting, ensure you have:
- Docker Desktop installed and running
- Docker Compose installed (comes with Docker Desktop)
- At least 4GB of RAM allocated to Docker

## Step 1: Verify Docker Installation

```powershell
# Check Docker version
docker --version

# Check Docker Compose version
docker-compose --version

# Verify Docker is running
docker ps
```

## Step 2: Build the Docker Image

```powershell
# Navigate to project directory
cd c:\Users\bharg\Downloads\ssel

# Build the Docker image
docker build -t blockchain-viewer:latest .

# Verify the image was created
docker images | Select-String "blockchain-viewer"
```

## Step 3: Create Docker Network

```powershell
# Create a custom network for the application
docker network create blockchain-network
```

## Step 4: Run Redis Container

```powershell
# Run Redis container
docker run -d `
  --name blockchain-redis `
  --network blockchain-network `
  -p 6379:6379 `
  redis:7-alpine

# Verify Redis is running
docker ps | Select-String "blockchain-redis"
```

## Step 5: Run Application Container

```powershell
# Run the application container
docker run -d `
  --name blockchain-viewer-app `
  --network blockchain-network `
  -p 3001:3001 `
  -e WEB3_PROVIDER_URL=https://ethereum-rpc.publicnode.com `
  -e REDIS_HOST=blockchain-redis `
  -e REDIS_PORT=6379 `
  -e NODE_ENV=production `
  -v ${PWD}/data:/app/data `
  -v ${PWD}/logs:/app/logs `
  blockchain-viewer:latest

# Check if container is running
docker ps | Select-String "blockchain-viewer-app"
```

## Step 6: View Logs

```powershell
# View application logs
docker logs -f blockchain-viewer-app

# View Redis logs
docker logs blockchain-redis
```

## Step 7: Test the Application

Open your browser and navigate to:
```
http://localhost:3001
```

## Using Docker Compose (Recommended)

Instead of running containers individually, use Docker Compose:

```powershell
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

## Docker Commands Cheat Sheet

```powershell
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop a container
docker stop blockchain-viewer-app

# Remove a container
docker rm blockchain-viewer-app

# Remove an image
docker rmi blockchain-viewer:latest

# View container logs
docker logs blockchain-viewer-app

# Execute command in running container
docker exec -it blockchain-viewer-app sh

# Inspect container
docker inspect blockchain-viewer-app

# View container resource usage
docker stats
```

## Troubleshooting

### Container won't start
```powershell
# Check container logs
docker logs blockchain-viewer-app

# Check if port is already in use
netstat -ano | findstr :3001
```

### Can't connect to Redis
```powershell
# Verify Redis is running
docker ps | Select-String "redis"

# Check network connectivity
docker exec blockchain-viewer-app ping blockchain-redis
```

### Permission issues with volumes
```powershell
# Ensure directories exist
New-Item -ItemType Directory -Force -Path logs,data

# Check file permissions
Get-Acl logs
Get-Acl data
```

## Clean Up

```powershell
# Stop and remove all containers
docker-compose down

# Remove all unused containers, networks, images
docker system prune -a

# Remove volumes
docker volume prune
```

## Next Steps

After successfully deploying with Docker, proceed to:
- [Kubernetes Deployment Guide](./KUBERNETES_DEPLOYMENT.md)
- [Production Best Practices](./DEPLOYMENT.md)
