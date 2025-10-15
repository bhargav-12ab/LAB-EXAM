# Blockchain Transaction Viewer

A secure, scalable web application for exploring blockchain transaction data with API key authentication and rate limiting. Built with Node.js and Web3.js following Secure DevOps principles.

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Node](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Security Features](#security-features)
- [Deployment](#deployment)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## 🌟 Overview

The Blockchain Transaction Viewer provides a secure and user-friendly interface to explore Ethereum blockchain data. Users can search for transactions, wallet addresses, and blocks through an intuitive web dashboard. The application implements enterprise-grade security features including API key authentication, rate limiting, and secure configuration management.

### Key Highlights

- 🔐 **Secure API Key Authentication** - SHA-256 hashed API keys with expiration support
- ⚡ **Rate Limiting** - Token-bucket algorithm with Redis backend
- 🚀 **High Performance** - Redis caching layer for frequently accessed data
- 🐳 **Containerized** - Docker and Kubernetes ready
- 📊 **Real-time Data** - Live blockchain network statistics
- 🎨 **Modern UI** - Responsive, intuitive interface
- 📝 **Comprehensive Logging** - Winston-based structured logging
- 🔒 **Secure DevOps** - Follows OWASP and security best practices

## ✨ Features

### Core Functionality

- **Transaction Search**: View detailed transaction information including sender, receiver, value, gas fees, and confirmations
- **Address Explorer**: Examine wallet balances and recent transaction history
- **Block Viewer**: Access detailed block information including miner, gas usage, and transaction count
- **Network Statistics**: Real-time network stats (latest block, gas prices, peer count)
- **Gas Price Monitor**: Current gas prices in Wei, Gwei, and Ether

### Security Features

- API key authentication with secure hashing
- Configurable rate limiting per API key and IP address
- Request validation and sanitization
- CORS and security headers (Helmet.js)
- Environment-based configuration
- Secure error handling (no sensitive data leakage)
- Docker security best practices (non-root user, minimal image)

### Performance Features

- Redis-based caching with configurable TTL
- In-memory cache fallback
- Efficient data fetching with Web3.js
- Response compression
- Connection pooling

## 🛠 Technology Stack

### Backend
- **Node.js** (v18+) - Runtime environment
- **Express.js** - Web framework
- **Web3.js** - Ethereum blockchain interaction
- **Redis** - Caching and rate limiting
- **Winston** - Structured logging
- **Helmet** - Security headers
- **Joi** - Input validation
- **bcryptjs** - Password hashing

### Frontend
- **HTML5/CSS3** - Structure and styling
- **Vanilla JavaScript** - Interactive functionality
- **Responsive Design** - Mobile-friendly interface

### DevOps
- **Docker** - Containerization
- **Kubernetes** - Orchestration
- **Docker Compose** - Multi-container setup
- **GitHub Actions** - CI/CD (optional)

## 📦 Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** >= 18.0.0 ([Download](https://nodejs.org/))
- **npm** >= 9.0.0 (comes with Node.js)
- **Redis** >= 7.0 ([Download](https://redis.io/download))
- **Docker** (optional, for containerized deployment)
- **Kubernetes/Minikube** (optional, for K8s deployment)

### Blockchain Provider

You'll need an Ethereum node provider API key from one of:

- [Infura](https://infura.io/) (recommended)
- [Alchemy](https://www.alchemy.com/)
- [QuickNode](https://www.quicknode.com/)
- Or your own Ethereum node

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd blockchain-transaction-viewer
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure Environment

Copy the example environment file and edit it:

```bash
cp .env.example .env
```

Edit `.env` with your configuration:

```env
# Server Configuration
NODE_ENV=development
PORT=3000
HOST=0.0.0.0

# Blockchain Provider
WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/YOUR_INFURA_PROJECT_ID
BLOCKCHAIN_NETWORK=mainnet

# Redis Configuration
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
REDIS_DB=0

# Rate Limiting
RATE_LIMIT_WINDOW_MS=60000
RATE_LIMIT_MAX_REQUESTS=60
RATE_LIMIT_PER_IP=100

# Cache Configuration
CACHE_TTL_SECONDS=300
ENABLE_CACHE=true

# Security
CORS_ORIGIN=*
TRUST_PROXY=false

# Logging
LOG_LEVEL=info
```

### 4. Start Redis

Make sure Redis is running:

```bash
# On Windows (if installed via installer)
redis-server

# On Linux/Mac
sudo service redis-server start
# or
redis-server
```

### 5. Generate API Key

Generate your first API key:

```bash
npm run generate-key
```

Follow the prompts to create an API key. **Save the generated key securely** - it won't be shown again.

### 6. Start the Application

```bash
# Development mode (with auto-restart)
npm run dev

# Production mode
npm start
```

The application will be available at `http://localhost:3000`

## ⚙️ Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `NODE_ENV` | Environment mode | `development` |
| `PORT` | Server port | `3000` |
| `HOST` | Server host | `0.0.0.0` |
| `WEB3_PROVIDER_URL` | Ethereum node URL | Required |
| `BLOCKCHAIN_NETWORK` | Network name | `mainnet` |
| `REDIS_HOST` | Redis host | `localhost` |
| `REDIS_PORT` | Redis port | `6379` |
| `REDIS_PASSWORD` | Redis password | `` |
| `RATE_LIMIT_WINDOW_MS` | Rate limit window | `60000` |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window | `60` |
| `RATE_LIMIT_PER_IP` | Max requests per IP | `100` |
| `CACHE_TTL_SECONDS` | Cache TTL | `300` |
| `ENABLE_CACHE` | Enable caching | `true` |
| `LOG_LEVEL` | Logging level | `info` |

### API Key Management

#### Create API Key

```bash
npm run generate-key
```

Interactive CLI for creating API keys with:
- Custom names
- Expiration dates
- Custom rate limits

#### Quick Generate

```bash
node src/utils/quickGenerate.js "My App Name"
```

#### List API Keys

```bash
npm run generate-key
# Select option 2
```

#### Revoke API Key

```bash
npm run generate-key
# Select option 3
```

## 📖 Usage

### Web Interface

1. Open `http://localhost:3000` in your browser
2. Enter your API key in the "API Key" field
3. Select the search type (Transaction, Address, or Block)
4. Enter your search query
5. Click "Search" to view results

### Example Searches

**Transaction Hash:**
```
0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060
```

**Ethereum Address:**
```
0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae
```

**Block Number:**
```
latest
12345678
0xBC614E
```

## 📡 API Documentation

### Base URL

```
http://localhost:3000/api
```

### Authentication

All API requests require an API key in the header:

```
x-api-key: btv_your_api_key_here
```

### Endpoints

#### Get Transaction

```http
GET /api/transaction/:hash
```

**Parameters:**
- `hash` - Transaction hash (0x...)

**Response:**
```json
{
  "success": true,
  "data": {
    "hash": "0x...",
    "from": "0x...",
    "to": "0x...",
    "value": "1.5",
    "valueWei": "1500000000000000000",
    "gasPrice": "0.00002",
    "gasPriceGwei": "20",
    "gas": "21000",
    "gasUsed": "21000",
    "blockNumber": "12345678",
    "status": "success",
    "timestamp": "2025-01-15T10:30:00.000Z",
    "confirmations": 150
  },
  "cached": false
}
```

#### Get Address Info

```http
GET /api/address/:address?limit=10
```

**Parameters:**
- `address` - Ethereum address (0x...)
- `limit` - Number of recent transactions (default: 10)

**Response:**
```json
{
  "success": true,
  "data": {
    "address": "0x...",
    "balance": "10.5",
    "balanceWei": "10500000000000000000",
    "transactionCount": "42",
    "recentTransactions": [...]
  },
  "cached": false
}
```

#### Get Block Info

```http
GET /api/block/:number
```

**Parameters:**
- `number` - Block number, hex, or "latest"/"earliest"/"pending"

**Response:**
```json
{
  "success": true,
  "data": {
    "number": "12345678",
    "hash": "0x...",
    "miner": "0x...",
    "timestamp": "2025-01-15T10:30:00.000Z",
    "transactionCount": 150,
    "gasUsed": "12500000",
    "gasLimit": "30000000"
  },
  "cached": false
}
```

#### Get Network Stats

```http
GET /api/stats
```

**Response:**
```json
{
  "success": true,
  "data": {
    "network": "mainnet",
    "latestBlock": "18500000",
    "gasPrice": "0.00002",
    "gasPriceGwei": "20",
    "peerCount": "25"
  }
}
```

#### Get Gas Price

```http
GET /api/gas
```

**Response:**
```json
{
  "success": true,
  "data": {
    "wei": "20000000000",
    "gwei": "20",
    "ether": "0.00002",
    "timestamp": "2025-01-15T10:30:00.000Z"
  }
}
```

### Error Responses

```json
{
  "success": false,
  "error": "ErrorType",
  "message": "Human-readable error message"
}
```

**Status Codes:**
- `200` - Success
- `400` - Bad Request (invalid input)
- `401` - Unauthorized (missing/invalid API key)
- `404` - Not Found
- `429` - Too Many Requests (rate limit exceeded)
- `500` - Internal Server Error
- `502` - Bad Gateway (blockchain provider error)
- `503` - Service Unavailable

### Rate Limiting

Rate limit information is included in response headers:

```
RateLimit-Limit: 60
RateLimit-Remaining: 45
RateLimit-Reset: 1642253400
```

When rate limit is exceeded:

```json
{
  "success": false,
  "error": "Too Many Requests",
  "message": "You have exceeded the rate limit. Please try again later.",
  "retryAfter": "30",
  "limit": "60",
  "remaining": "0"
}
```

## 🔒 Security Features

### API Key Security

- **Hashing**: API keys are hashed using bcrypt (SHA-256) before storage
- **Salt Rounds**: Configurable salt rounds (default: 10)
- **No Plain Storage**: Raw keys are never logged or stored
- **Expiration**: Optional expiration dates
- **Revocation**: Keys can be revoked instantly

### Rate Limiting

- **Token Bucket Algorithm**: Prevents abuse and DoS attacks
- **Redis Backend**: Distributed rate limiting
- **Per-Key & Per-IP**: Dual-layer protection
- **Custom Limits**: Per-key rate limit overrides
- **Graceful Degradation**: Memory fallback if Redis unavailable

### Request Security

- **Input Validation**: Joi schema validation
- **Sanitization**: Prevents injection attacks
- **CORS**: Configurable origin restrictions
- **Helmet**: Security headers (CSP, XSS protection, etc.)
- **Error Handling**: No sensitive data in error responses

### Infrastructure Security

- **Environment Variables**: Sensitive config in .env
- **Docker Security**: Non-root user, minimal image
- **Kubernetes**: Network policies, resource limits
- **HTTPS**: Enforce HTTPS in production
- **Logging**: Audit trail of all requests

## 🐳 Deployment

### Docker Deployment

#### Build Image

```bash
docker build -t blockchain-viewer:latest .
```

#### Run Container

```bash
# Create .env file first
cp .env.example .env
# Edit .env with your configuration

# Run container
docker run -d \
  --name blockchain-viewer \
  -p 3000:3000 \
  --env-file .env \
  blockchain-viewer:latest
```

#### Docker Compose

```bash
# Start all services (app + Redis)
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Kubernetes Deployment

#### Prerequisites

- Kubernetes cluster (or Minikube for local testing)
- kubectl configured

#### Deploy to Kubernetes

1. **Update Configuration**

Edit `k8s/config.yaml` with your settings:

```yaml
stringData:
  WEB3_PROVIDER_URL: "https://mainnet.infura.io/v3/YOUR_PROJECT_ID"
```

2. **Apply Configurations**

```bash
# Create namespace (optional)
kubectl create namespace blockchain-viewer

# Apply all configurations
kubectl apply -f k8s/pvc.yaml
kubectl apply -f k8s/config.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/hpa.yaml
```

3. **Verify Deployment**

```bash
# Check pods
kubectl get pods

# Check services
kubectl get services

# Get external IP
kubectl get service blockchain-viewer-service
```

4. **Access Application**

```bash
# Port forward (for testing)
kubectl port-forward service/blockchain-viewer-service 3000:80

# Or access via LoadBalancer IP
curl http://<EXTERNAL-IP>
```

#### Minikube Deployment

```bash
# Start Minikube
minikube start

# Build image in Minikube
eval $(minikube docker-env)
docker build -t blockchain-viewer:latest .

# Deploy
kubectl apply -f k8s/

# Access service
minikube service blockchain-viewer-service
```

#### Scaling

```bash
# Manual scaling
kubectl scale deployment blockchain-viewer-deployment --replicas=5

# Auto-scaling is configured via HPA (hpa.yaml)
# Scales between 2-10 pods based on CPU/Memory usage
```

#### Monitor Deployment

```bash
# View logs
kubectl logs -f deployment/blockchain-viewer-deployment

# Describe pod
kubectl describe pod <pod-name>

# Execute command in pod
kubectl exec -it <pod-name> -- /bin/sh
```

## 👨‍💻 Development

### Project Structure

```
blockchain-transaction-viewer/
├── src/
│   ├── middleware/
│   │   ├── auth.js              # API key authentication
│   │   ├── rateLimiter.js       # Rate limiting
│   │   ├── validator.js         # Input validation
│   │   └── errorHandler.js      # Error handling
│   ├── routes/
│   │   └── api.js               # API routes
│   ├── services/
│   │   ├── web3Service.js       # Blockchain interaction
│   │   └── cacheService.js      # Redis caching
│   ├── utils/
│   │   ├── logger.js            # Winston logger
│   │   ├── generateApiKey.js    # API key CLI
│   │   └── quickGenerate.js     # Quick key generator
│   └── server.js                # Express server
├── public/
│   ├── index.html               # Frontend HTML
│   ├── css/
│   │   └── styles.css           # Styles
│   └── js/
│       └── app.js               # Frontend JavaScript
├── k8s/
│   ├── deployment.yaml          # K8s deployment
│   ├── redis.yaml               # Redis deployment
│   ├── config.yaml              # ConfigMap & Secrets
│   ├── pvc.yaml                 # Persistent volumes
│   └── hpa.yaml                 # Auto-scaling
├── logs/                        # Application logs
├── data/                        # API keys storage
├── .env.example                 # Environment template
├── .gitignore                   # Git ignore rules
├── Dockerfile                   # Docker image
├── docker-compose.yml           # Docker Compose
├── package.json                 # Dependencies
└── README.md                    # Documentation
```

### Running Tests

```bash
npm test
```

### Code Style

- Follow ESLint rules
- Use async/await over callbacks
- Add JSDoc comments for functions
- Keep functions small and focused

### Adding New Features

1. Create feature branch
2. Implement feature with tests
3. Update documentation
4. Submit pull request

## 🔧 Troubleshooting

### Common Issues

#### Redis Connection Error

```
Error: Redis Client Error: connect ECONNREFUSED
```

**Solution:** Ensure Redis is running:
```bash
redis-server
```

#### Web3 Provider Error

```
Error: Failed to fetch transaction: invalid JSON-RPC
```

**Solution:** Check your `WEB3_PROVIDER_URL` in `.env` file.

#### Port Already in Use

```
Error: listen EADDRINUSE: address already in use :::3000
```

**Solution:** Change port in `.env` or kill process:
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Linux/Mac
lsof -ti:3000 | xargs kill -9
```

#### API Key Not Working

**Solution:**
1. Verify API key format (`btv_...`)
2. Check if key is revoked
3. Generate new key: `npm run generate-key`

### Debug Mode

Enable debug logging:

```env
LOG_LEVEL=debug
```

View logs:

```bash
tail -f logs/combined.log
```

### Health Check

```bash
curl http://localhost:3000/health
```

Expected response:
```json
{
  "status": "healthy",
  "timestamp": "2025-10-15T12:00:00.000Z",
  "uptime": 3600
}
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Contribution Guidelines

- Write clear commit messages
- Add tests for new features
- Update documentation
- Follow existing code style
- Keep PRs focused and small

## 📄 License

This project is licensed under the MIT License - see below for details:

```
MIT License

Copyright (c) 2025 Blockchain Transaction Viewer

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 📞 Support

For support, please:

1. Check the [Troubleshooting](#troubleshooting) section
2. Search existing issues on GitHub
3. Create a new issue with detailed information

## 🙏 Acknowledgments

- Web3.js team for the excellent library
- Infura for blockchain infrastructure
- Redis team for the caching solution
- Open source community

---

**Built with ❤️ for the Secure DevOps Project**

**Version:** 1.0.0  
**Last Updated:** October 15, 2025
