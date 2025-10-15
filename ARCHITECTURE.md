# Blockchain Transaction Viewer - Visual Architecture

This document provides visual diagrams and flowcharts for the Blockchain Transaction Viewer project.

## System Architecture Diagram

```
┌────────────────────────────────────────────────────────────────────────┐
│                          CLIENT LAYER                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                 │
│  │   Browser    │  │   Mobile     │  │   API        │                 │
│  │              │  │              │  │   Client     │                 │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘                 │
│         │                 │                  │                          │
│         └─────────────────┴──────────────────┘                          │
│                           │                                             │
│                           │ HTTPS                                       │
└───────────────────────────┼─────────────────────────────────────────────┘
                            │
                            ▼
┌────────────────────────────────────────────────────────────────────────┐
│                       LOAD BALANCER / INGRESS                           │
│  ┌──────────────────────────────────────────────────────────────┐     │
│  │  Nginx / Kubernetes Ingress / Cloud Load Balancer            │     │
│  │  - SSL/TLS Termination                                       │     │
│  │  - Request Distribution                                      │     │
│  │  - Health Checks                                             │     │
│  └──────────────────────────────────────────────────────────────┘     │
└───────────────────────────┬────────────────────────────────────────────┘
                            │
                            ▼
┌────────────────────────────────────────────────────────────────────────┐
│                     APPLICATION LAYER (Node.js)                         │
│  ┌──────────────────────────────────────────────────────────────┐     │
│  │                    Express.js Server                          │     │
│  │  ┌────────────────────────────────────────────────────────┐  │     │
│  │  │              Middleware Stack                          │  │     │
│  │  │  1. Helmet (Security Headers)                          │  │     │
│  │  │  2. CORS (Cross-Origin Control)                        │  │     │
│  │  │  3. Body Parser (JSON/URL Encoded)                     │  │     │
│  │  │  4. Request Logger                                     │  │     │
│  │  └────────────────────────────────────────────────────────┘  │     │
│  │                                                               │     │
│  │  ┌────────────────────────────────────────────────────────┐  │     │
│  │  │              Protected Routes                          │  │     │
│  │  │  5. Authentication Middleware (API Key)                │  │     │
│  │  │  6. Rate Limiter Middleware                           │  │     │
│  │  │  7. Input Validator Middleware                        │  │     │
│  │  └────────────────────────────────────────────────────────┘  │     │
│  │                                                               │     │
│  │  ┌────────────────────────────────────────────────────────┐  │     │
│  │  │              Route Handlers                            │  │     │
│  │  │  - /api/transaction/:hash                              │  │     │
│  │  │  - /api/address/:address                               │  │     │
│  │  │  - /api/block/:number                                  │  │     │
│  │  │  - /api/stats                                          │  │     │
│  │  │  - /api/gas                                            │  │     │
│  │  └────────────────────────────────────────────────────────┘  │     │
│  │                                                               │     │
│  │  ┌────────────────────────────────────────────────────────┐  │     │
│  │  │              Error Handler                             │  │     │
│  │  │  - Centralized Error Processing                        │  │     │
│  │  │  - Error Logging                                       │  │     │
│  │  │  - Safe Error Responses                                │  │     │
│  │  └────────────────────────────────────────────────────────┘  │     │
│  └──────────────────────────────────────────────────────────────┘     │
└──────────────┬────────────────────────┬────────────────────────────────┘
               │                        │
               ▼                        ▼
┌──────────────────────────┐  ┌──────────────────────────┐
│    CACHE LAYER (Redis)   │  │  BLOCKCHAIN LAYER        │
│  ┌────────────────────┐  │  │  ┌────────────────────┐  │
│  │  Cache Service     │  │  │  │  Web3.js Service   │  │
│  │  - Get cached data │  │  │  │  - Transaction API │  │
│  │  - Set cache       │  │  │  │  - Address API     │  │
│  │  - TTL management  │  │  │  │  - Block API       │  │
│  │  - Memory fallback │  │  │  │  - Network stats   │  │
│  └────────────────────┘  │  │  └─────────┬──────────┘  │
│                          │  │            │              │
│  ┌────────────────────┐  │  │            │              │
│  │  Rate Limiter      │  │  └────────────┼──────────────┘
│  │  - Token bucket    │  │               │
│  │  - Key tracking    │  │               ▼
│  │  - IP tracking     │  │  ┌──────────────────────────┐
│  └────────────────────┘  │  │  Ethereum Network        │
└──────────────────────────┘  │  (via Infura/Alchemy)    │
                              │  - Mainnet               │
                              │  - Testnet (optional)    │
                              └──────────────────────────┘
```

## Request Flow Diagram

```
┌─────────┐
│ Client  │
└────┬────┘
     │ 1. HTTP Request (with API key)
     ▼
┌─────────────────┐
│  API Gateway    │
│  (Nginx/K8s)    │
└────┬────────────┘
     │ 2. Forward to App
     ▼
┌─────────────────────────────────┐
│  Express Server                 │
│  ┌────────────────────────────┐ │
│  │ Security Middleware        │ │
│  │ (Helmet, CORS)             │ │
│  └────────┬───────────────────┘ │
│           │ 3. Apply security   │
│           ▼                     │
│  ┌────────────────────────────┐ │
│  │ Authentication             │ │
│  │ - Validate API key         │ │
│  │ - Hash comparison          │ │
│  └────────┬───────────────────┘ │
│           │ 4. If valid         │
│           ▼                     │
│  ┌────────────────────────────┐ │
│  │ Rate Limiter               │ │
│  │ - Check Redis              │ │
│  │ - Increment counter        │ │
│  │ - Return if exceeded       │ │
│  └────────┬───────────────────┘ │
│           │ 5. If not exceeded  │
│           ▼                     │
│  ┌────────────────────────────┐ │
│  │ Input Validator            │ │
│  │ - Joi schema validation    │ │
│  │ - Sanitization             │ │
│  └────────┬───────────────────┘ │
│           │ 6. If valid         │
│           ▼                     │
│  ┌────────────────────────────┐ │
│  │ Route Handler              │ │
│  └────────┬───────────────────┘ │
└───────────┼─────────────────────┘
            │ 7. Check cache
            ▼
       ┌─────────┐
       │  Redis  │
       └────┬────┘
            │
       ┌────┴────┐
       │         │
   Cache Hit   Cache Miss
       │         │
       │         │ 8. Fetch from Web3
       │         ▼
       │    ┌──────────┐
       │    │  Web3.js │
       │    └────┬─────┘
       │         │ 9. Query blockchain
       │         ▼
       │    ┌──────────────┐
       │    │  Ethereum    │
       │    │  Network     │
       │    └────┬─────────┘
       │         │ 10. Return data
       │         ▼
       │    ┌──────────┐
       │    │ Cache it │
       │    └────┬─────┘
       │         │
       └────┬────┘
            │ 11. Format response
            ▼
       ┌──────────┐
       │  Client  │
       └──────────┘
```

## Authentication Flow

```
┌───────────────────────────────────────────────────────────┐
│              API Key Authentication Flow                  │
└───────────────────────────────────────────────────────────┘

1. KEY GENERATION
   ┌──────────────┐
   │  Admin/User  │
   └──────┬───────┘
          │ npm run generate-key
          ▼
   ┌─────────────────────────┐
   │  Generate UUID          │
   │  apiKey = btv_${uuid}   │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Hash with bcrypt       │
   │  (SHA-256, 10 rounds)   │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Store hashed key       │
   │  in data/api-keys.json  │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Return plain key       │
   │  (shown only once)      │
   └─────────────────────────┘


2. KEY VALIDATION
   ┌──────────────┐
   │   Client     │
   └──────┬───────┘
          │ Request with x-api-key header
          ▼
   ┌─────────────────────────┐
   │  Extract API key        │
   │  from header            │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Load stored keys       │
   │  from file              │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  For each stored key:   │
   │  - Skip if revoked      │
   │  - Check expiration     │
   │  - Compare hash         │
   └──────┬──────────────────┘
          │
     ┌────┴────┐
     │         │
  Match      No Match
     │         │
     ▼         ▼
  Allow     Return 401
  Request   Unauthorized
```

## Rate Limiting Flow

```
┌───────────────────────────────────────────────────────────┐
│              Rate Limiting Flow (Token Bucket)            │
└───────────────────────────────────────────────────────────┘

   ┌──────────────┐
   │   Request    │
   └──────┬───────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Determine rate key     │
   │  key:${keyId}           │
   │  or ip:${ip}            │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Query Redis for        │
   │  current bucket state   │
   └──────┬──────────────────┘
          │
     ┌────┴────┐
     │         │
  Exists    New Key
     │         │
     │         ▼
     │    ┌─────────────────┐
     │    │ Initialize      │
     │    │ tokens = max    │
     │    │ timestamp = now │
     │    └────┬────────────┘
     │         │
     └────┬────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Calculate elapsed time │
   │  Refill tokens based    │
   │  on time passed         │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Tokens available?      │
   └──────┬──────────────────┘
          │
     ┌────┴────┐
     │         │
   Yes         No
     │         │
     ▼         ▼
  ┌──────┐  ┌──────────────┐
  │Allow │  │ Return 429   │
  │      │  │ Too Many     │
  │Decr- │  │ Requests     │
  │ement │  │              │
  │token │  │ Set Retry-   │
  │      │  │ After header │
  └──┬───┘  └──────────────┘
     │
     ▼
  ┌─────────────────────────┐
  │  Update Redis           │
  │  - New token count      │
  │  - New timestamp        │
  │  - Set TTL (60s)        │
  └─────────────────────────┘
```

## Caching Strategy

```
┌───────────────────────────────────────────────────────────┐
│                   Caching Strategy                        │
└───────────────────────────────────────────────────────────┘

Request Type          Cache Key           TTL      Strategy
─────────────────────────────────────────────────────────────
Transaction           tx:{hash}           300s     Cache on first fetch
Address Info          addr:{address}      300s     Cache balance & txs
Block Info            block:{number}      300s     Immutable once mined
Network Stats         stats:network       30s      Frequently updated
Gas Prices            gas:prices          15s      Real-time data

Cache Flow:
   ┌──────────────┐
   │   Request    │
   └──────┬───────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Generate cache key     │
   └──────┬──────────────────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Check Redis            │
   └──────┬──────────────────┘
          │
     ┌────┴────┐
     │         │
   HIT        MISS
     │         │
     │         ▼
     │    ┌─────────────────┐
     │    │ Fetch from Web3 │
     │    └────┬────────────┘
     │         │
     │         ▼
     │    ┌─────────────────┐
     │    │ Store in Redis  │
     │    │ with TTL        │
     │    └────┬────────────┘
     │         │
     └────┬────┘
          │
          ▼
   ┌─────────────────────────┐
   │  Return to client       │
   │  with cached flag       │
   └─────────────────────────┘

Invalidation:
- Time-based (TTL expiration)
- No manual invalidation
- Different TTLs for different data types
```

## Deployment Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    Kubernetes Deployment                        │
└─────────────────────────────────────────────────────────────────┘

                    ┌──────────────────┐
                    │  Load Balancer   │
                    │  Service         │
                    └────────┬─────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
         ┌──────▼──────┐           ┌─────▼───────┐
         │   Pod 1     │           │   Pod 2     │
         │  ┌────────┐ │           │  ┌────────┐ │
         │  │  App   │ │           │  │  App   │ │
         │  └───┬────┘ │           │  └───┬────┘ │
         └──────┼──────┘           └──────┼──────┘
                │                         │
                └────────┬────────────────┘
                         │
                    ┌────▼─────┐
                    │  Redis   │
                    │  Service │
                    │ ┌──────┐ │
                    │ │ Pod  │ │
                    │ └──┬───┘ │
                    └────┼─────┘
                         │
                    ┌────▼─────┐
                    │   PVC    │
                    │  Volume  │
                    └──────────┘

Components:
- Deployment: 3 replicas (default)
- Service: LoadBalancer type
- Redis: StatefulSet with PVC
- HPA: Auto-scale 2-10 pods
- ConfigMap: Environment config
- Secret: Sensitive data
- Ingress: External access (optional)
```

## Security Layers

```
┌─────────────────────────────────────────────────────────────────┐
│                    Security Layers                              │
└─────────────────────────────────────────────────────────────────┘

Layer 1: Network Security
┌─────────────────────────────────────┐
│ - HTTPS/TLS                         │
│ - Firewall rules                    │
│ - Network policies (K8s)            │
│ - VPC/Private networks              │
└─────────────────────────────────────┘
                 │
                 ▼
Layer 2: Application Security
┌─────────────────────────────────────┐
│ - CORS restrictions                 │
│ - Security headers (Helmet)         │
│ - API key authentication            │
│ - Rate limiting                     │
│ - Input validation                  │
└─────────────────────────────────────┘
                 │
                 ▼
Layer 3: Data Security
┌─────────────────────────────────────┐
│ - Hashed API keys (SHA-256)         │
│ - Environment variables             │
│ - Kubernetes secrets                │
│ - No sensitive data in logs         │
└─────────────────────────────────────┘
                 │
                 ▼
Layer 4: Infrastructure Security
┌─────────────────────────────────────┐
│ - Non-root container user           │
│ - Minimal Docker image              │
│ - Resource limits                   │
│ - Regular updates                   │
│ - Security scanning                 │
└─────────────────────────────────────┘
```

## Data Flow Matrix

```
┌────────────┬──────────┬─────────┬──────────┬─────────────┐
│ Endpoint   │ Cache?   │ Web3?   │ Redis?   │ Auth?       │
├────────────┼──────────┼─────────┼──────────┼─────────────┤
│ /health    │    No    │   No    │    No    │    No       │
│ /tx/:hash  │   Yes    │   Yes   │   Yes    │    Yes      │
│ /address/  │   Yes    │   Yes   │   Yes    │    Yes      │
│ /block/    │   Yes    │   Yes   │   Yes    │    Yes      │
│ /stats     │   Yes    │   Yes   │   Yes    │    Yes      │
│ /gas       │   Yes    │   Yes   │   Yes    │    Yes      │
└────────────┴──────────┴─────────┴──────────┴─────────────┘

Cache TTL:
- Transactions: 300s
- Addresses: 300s
- Blocks: 300s
- Stats: 30s
- Gas: 15s
```

---

**Last Updated**: October 15, 2025
