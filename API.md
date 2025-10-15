# API Documentation

Complete API reference for the Blockchain Transaction Viewer.

## Base URL

```
http://localhost:3000/api
```

For production: `https://your-domain.com/api`

## Authentication

All API endpoints (except `/health`) require authentication via API key.

### Header

```
x-api-key: btv_your_api_key_here
```

### Getting an API Key

```bash
npm run generate-key
```

## Rate Limiting

- **Default:** 60 requests per minute per API key
- **Per IP:** 100 requests per minute
- **Custom limits:** Available per API key

Rate limit headers in response:
```
RateLimit-Limit: 60
RateLimit-Remaining: 45
RateLimit-Reset: 1642253400
```

## Endpoints

### Health Check

Check if the API is running.

```http
GET /health
```

**Authentication:** Not required

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2025-10-15T12:00:00.000Z",
  "uptime": 3600.5
}
```

---

### Get Transaction

Retrieve detailed information about a transaction.

```http
GET /api/transaction/:hash
```

**Parameters:**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| hash | string | Yes | Transaction hash (0x...) |

**Example:**
```bash
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/transaction/0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "hash": "0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060",
    "from": "0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae",
    "to": "0x5df9b87991262f6ba471f09758cde1c0fc1de734",
    "value": "1.5",
    "valueWei": "1500000000000000000",
    "gasPrice": "0.00002",
    "gasPriceGwei": "20",
    "gas": "21000",
    "gasUsed": "21000",
    "nonce": "0",
    "blockNumber": "12345678",
    "blockHash": "0x...",
    "transactionIndex": "0",
    "input": "0x",
    "status": "success",
    "timestamp": "2025-01-15T10:30:00.000Z",
    "confirmations": 150
  },
  "cached": false
}
```

**Error Responses:**

- `400 Bad Request` - Invalid transaction hash format
- `401 Unauthorized` - Missing or invalid API key
- `404 Not Found` - Transaction not found
- `429 Too Many Requests` - Rate limit exceeded

---

### Get Address Info

Get information about an Ethereum address including balance and recent transactions.

```http
GET /api/address/:address?limit=10
```

**Parameters:**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| address | string | Yes | Ethereum address (0x...) |
| limit | integer | No | Number of recent transactions (default: 10) |

**Example:**
```bash
curl -H "x-api-key: btv_your_key" \
  "http://localhost:3000/api/address/0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae?limit=5"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "address": "0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae",
    "balance": "10.5",
    "balanceWei": "10500000000000000000",
    "transactionCount": "42",
    "recentTransactions": [
      {
        "hash": "0x...",
        "from": "0x...",
        "to": "0x...",
        "value": "0.5",
        "blockNumber": "12345678",
        "timestamp": "2025-01-15T10:30:00.000Z"
      }
    ],
    "note": "Showing recent transactions from last 100 blocks..."
  },
  "cached": false
}
```

**Error Responses:**

- `400 Bad Request` - Invalid address format
- `401 Unauthorized` - Missing or invalid API key
- `429 Too Many Requests` - Rate limit exceeded

---

### Get Block Info

Get detailed information about a specific block.

```http
GET /api/block/:number
```

**Parameters:**

| Name | Type | Required | Description |
|------|------|----------|-------------|
| number | string/integer | Yes | Block number, hex, or "latest"/"earliest"/"pending" |

**Examples:**

```bash
# Latest block
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/block/latest

# Specific block number
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/block/12345678

# Hex block number
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/block/0xBC614E
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "number": "12345678",
    "hash": "0x...",
    "parentHash": "0x...",
    "miner": "0x...",
    "timestamp": "2025-01-15T10:30:00.000Z",
    "transactionCount": 150,
    "gasUsed": "12500000",
    "gasLimit": "30000000",
    "baseFeePerGas": "0.00002",
    "difficulty": "12345678901234567890",
    "totalDifficulty": "123456789012345678901234567890",
    "size": "50000",
    "nonce": "0x1234567890abcdef",
    "extraData": "0x..."
  },
  "cached": false
}
```

**Error Responses:**

- `400 Bad Request` - Invalid block number format
- `401 Unauthorized` - Missing or invalid API key
- `404 Not Found` - Block not found
- `429 Too Many Requests` - Rate limit exceeded

---

### Get Network Stats

Get current blockchain network statistics.

```http
GET /api/stats
```

**Example:**
```bash
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/stats
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "network": "mainnet",
    "latestBlock": "18500000",
    "gasPrice": "0.00002",
    "gasPriceGwei": "20",
    "peerCount": "25",
    "timestamp": "2025-10-15T12:00:00.000Z",
    "difficulty": "12345678901234567890"
  },
  "cached": true
}
```

**Note:** This endpoint is cached for 30 seconds.

---

### Get Gas Price

Get current gas price information.

```http
GET /api/gas
```

**Example:**
```bash
curl -H "x-api-key: btv_your_key" \
  http://localhost:3000/api/gas
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "wei": "20000000000",
    "gwei": "20",
    "ether": "0.00002",
    "timestamp": "2025-10-15T12:00:00.000Z"
  },
  "cached": false
}
```

**Note:** This endpoint is cached for 15 seconds.

---

## Error Handling

All errors follow this format:

```json
{
  "success": false,
  "error": "ErrorType",
  "message": "Human-readable error message"
}
```

### Error Types

| Status Code | Error Type | Description |
|-------------|-----------|-------------|
| 400 | Bad Request | Invalid input or parameters |
| 401 | Unauthorized | Missing or invalid API key |
| 404 | Not Found | Resource not found |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Server error |
| 502 | Bad Gateway | Blockchain provider error |
| 503 | Service Unavailable | Service temporarily down |

### Example Error Responses

**Invalid Transaction Hash (400):**
```json
{
  "success": false,
  "error": "Bad Request",
  "message": "Invalid transaction hash format. Must be 0x followed by 64 hexadecimal characters."
}
```

**Missing API Key (401):**
```json
{
  "success": false,
  "error": "Unauthorized",
  "message": "Missing or invalid API key",
  "hint": "Include your API key in the 'x-api-key' header"
}
```

**Rate Limit Exceeded (429):**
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

**Transaction Not Found (404):**
```json
{
  "success": false,
  "error": "Not Found",
  "message": "Transaction not found"
}
```

---

## Code Examples

### JavaScript (Fetch)

```javascript
const apiKey = 'btv_your_api_key';
const baseUrl = 'http://localhost:3000/api';

async function getTransaction(hash) {
  const response = await fetch(`${baseUrl}/transaction/${hash}`, {
    headers: {
      'x-api-key': apiKey
    }
  });
  
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message);
  }
  
  const data = await response.json();
  return data.data;
}

// Usage
getTransaction('0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060')
  .then(tx => console.log(tx))
  .catch(err => console.error(err));
```

### Node.js (Axios)

```javascript
const axios = require('axios');

const api = axios.create({
  baseURL: 'http://localhost:3000/api',
  headers: {
    'x-api-key': 'btv_your_api_key'
  }
});

// Get transaction
api.get('/transaction/0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060')
  .then(res => console.log(res.data.data))
  .catch(err => console.error(err.response.data));

// Get address
api.get('/address/0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae?limit=5')
  .then(res => console.log(res.data.data))
  .catch(err => console.error(err.response.data));
```

### Python (Requests)

```python
import requests

API_KEY = 'btv_your_api_key'
BASE_URL = 'http://localhost:3000/api'

headers = {
    'x-api-key': API_KEY
}

# Get transaction
response = requests.get(
    f'{BASE_URL}/transaction/0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060',
    headers=headers
)

if response.status_code == 200:
    data = response.json()
    print(data['data'])
else:
    error = response.json()
    print(f"Error: {error['message']}")
```

### cURL

```bash
# Set your API key
export API_KEY="btv_your_api_key"

# Get transaction
curl -H "x-api-key: $API_KEY" \
  http://localhost:3000/api/transaction/0x5c504ed432cb51138bcf09aa5e8a410dd4a1e204ef84bfed1be16dfba1b22060

# Get address with limit
curl -H "x-api-key: $API_KEY" \
  "http://localhost:3000/api/address/0xde0b295669a9fd93d5f28d9ec85e40f4cb697bae?limit=10"

# Get latest block
curl -H "x-api-key: $API_KEY" \
  http://localhost:3000/api/block/latest

# Get network stats
curl -H "x-api-key: $API_KEY" \
  http://localhost:3000/api/stats
```

---

## Best Practices

### 1. Error Handling

Always handle errors properly:

```javascript
try {
  const response = await fetch(url, { headers });
  
  if (!response.ok) {
    const error = await response.json();
    
    // Handle rate limit
    if (response.status === 429) {
      const retryAfter = response.headers.get('Retry-After');
      console.log(`Rate limited. Retry after ${retryAfter} seconds`);
      return;
    }
    
    throw new Error(error.message);
  }
  
  const data = await response.json();
  return data.data;
} catch (error) {
  console.error('API Error:', error.message);
}
```

### 2. Rate Limit Monitoring

Monitor rate limit headers:

```javascript
const remaining = response.headers.get('RateLimit-Remaining');
const limit = response.headers.get('RateLimit-Limit');

console.log(`Rate limit: ${remaining}/${limit} remaining`);

if (remaining < 10) {
  console.warn('Approaching rate limit!');
}
```

### 3. Caching

Respect the `cached` flag to avoid unnecessary requests:

```javascript
const result = await getTransaction(hash);

if (result.cached) {
  console.log('Result from cache');
} else {
  console.log('Fresh result from blockchain');
}
```

### 4. Retry Logic

Implement exponential backoff for retries:

```javascript
async function fetchWithRetry(url, options, maxRetries = 3) {
  for (let i = 0; i < maxRetries; i++) {
    try {
      const response = await fetch(url, options);
      
      if (response.status === 429) {
        const retryAfter = parseInt(response.headers.get('Retry-After') || '1');
        await new Promise(resolve => setTimeout(resolve, retryAfter * 1000));
        continue;
      }
      
      return response;
    } catch (error) {
      if (i === maxRetries - 1) throw error;
      
      // Exponential backoff
      await new Promise(resolve => setTimeout(resolve, Math.pow(2, i) * 1000));
    }
  }
}
```

---

## Support

For API support:
- GitHub Issues: [repository-url]/issues
- Email: api-support@example.com
- Documentation: See README.md

---

Last Updated: October 15, 2025
