# Quick Start Guide

Get the Blockchain Transaction Viewer running in 5 minutes!

## Prerequisites

- Node.js 18+
- Redis
- Infura/Alchemy API key

## Steps

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` and add your Infura URL:
```env
WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/YOUR_PROJECT_ID
```

### 3. Start Redis

```bash
redis-server
```

### 4. Generate API Key

```bash
npm run generate-key
```

Save the generated API key!

### 5. Start Application

```bash
npm start
```

### 6. Open Browser

Visit: http://localhost:3000

Enter your API key and start exploring!

## Docker Quick Start

```bash
# Configure .env first
cp .env.example .env

# Start with Docker Compose
docker-compose up -d

# Generate API key in container
docker exec -it blockchain-viewer node src/utils/quickGenerate.js "My Key"
```

## Need Help?

See the full [README.md](README.md) for detailed documentation.
