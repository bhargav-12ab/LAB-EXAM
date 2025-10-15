# Code Refactoring Guide

## Overview

This guide covers refactoring improvements for better code quality, maintainability, and scalability.

## Refactoring Phases

### Phase 1: Environment Configuration
### Phase 2: Error Handling
### Phase 3: Service Layer Architecture
### Phase 4: Middleware Improvements
### Phase 5: Testing Infrastructure

---

## Phase 1: Environment Configuration Refactoring

### Current Issues
- Environment variables scattered across files
- No validation for required variables
- No type checking for numeric values
- No default value management

### Improvements

**Create: `src/config/index.js`**
```javascript
const logger = require('../utils/logger');

class ConfigurationError extends Error {
  constructor(message) {
    super(message);
    this.name = 'ConfigurationError';
  }
}

function getEnvVar(key, defaultValue = undefined, required = false) {
  const value = process.env[key] || defaultValue;
  
  if (required && !value) {
    throw new ConfigurationError(`Required environment variable ${key} is not set`);
  }
  
  return value;
}

function getEnvInt(key, defaultValue = undefined, required = false) {
  const value = getEnvVar(key, defaultValue?.toString(), required);
  const parsed = parseInt(value, 10);
  
  if (isNaN(parsed)) {
    throw new ConfigurationError(`Environment variable ${key} must be a valid integer`);
  }
  
  return parsed;
}

function getEnvBool(key, defaultValue = false) {
  const value = getEnvVar(key, defaultValue.toString());
  return value === 'true' || value === '1';
}

const config = {
  // Server Configuration
  server: {
    env: getEnvVar('NODE_ENV', 'development'),
    port: getEnvInt('PORT', 3001),
    host: getEnvVar('HOST', '0.0.0.0'),
    trustProxy: getEnvBool('TRUST_PROXY', false),
  },

  // Blockchain Configuration
  blockchain: {
    providerUrl: getEnvVar('WEB3_PROVIDER_URL', null, true),
    network: getEnvVar('BLOCKCHAIN_NETWORK', 'mainnet'),
    requestTimeout: getEnvInt('WEB3_TIMEOUT_MS', 15000),
  },

  // Redis Configuration
  redis: {
    host: getEnvVar('REDIS_HOST', 'localhost'),
    port: getEnvInt('REDIS_PORT', 6379),
    password: getEnvVar('REDIS_PASSWORD', ''),
    db: getEnvInt('REDIS_DB', 0),
  },

  // Rate Limiting Configuration
  rateLimit: {
    windowMs: getEnvInt('RATE_LIMIT_WINDOW_MS', 60000),
    maxRequests: getEnvInt('RATE_LIMIT_MAX_REQUESTS', 60),
    maxPerIp: getEnvInt('RATE_LIMIT_PER_IP', 100),
  },

  // API Key Configuration
  apiKey: {
    header: getEnvVar('API_KEY_HEADER', 'x-api-key'),
    saltRounds: getEnvInt('API_KEY_SALT_ROUNDS', 10),
  },

  // Cache Configuration
  cache: {
    ttlSeconds: getEnvInt('CACHE_TTL_SECONDS', 300),
    enabled: getEnvBool('ENABLE_CACHE', true),
  },

  // Security Configuration
  security: {
    corsOrigin: getEnvVar('CORS_ORIGIN', '*'),
  },

  // Logging Configuration
  logging: {
    level: getEnvVar('LOG_LEVEL', 'info'),
    file: getEnvVar('LOG_FILE', 'logs/app.log'),
  },

  // Helper methods
  isDevelopment() {
    return this.server.env === 'development';
  },

  isProduction() {
    return this.server.env === 'production';
  },

  validate() {
    logger.info('Validating configuration...');
    
    // Validate Web3 provider URL
    if (!this.blockchain.providerUrl.startsWith('http')) {
      throw new ConfigurationError('WEB3_PROVIDER_URL must be a valid HTTP(S) URL');
    }

    // Validate port range
    if (this.server.port < 1 || this.server.port > 65535) {
      throw new ConfigurationError('PORT must be between 1 and 65535');
    }

    // Validate Redis port
    if (this.redis.port < 1 || this.redis.port > 65535) {
      throw new ConfigurationError('REDIS_PORT must be between 1 and 65535');
    }

    logger.info('Configuration validated successfully');
    return true;
  },

  print() {
    logger.info('Current Configuration:', {
      server: {
        env: this.server.env,
        port: this.server.port,
        host: this.server.host,
      },
      blockchain: {
        network: this.blockchain.network,
        providerUrl: this.blockchain.providerUrl.substring(0, 30) + '...',
      },
      redis: {
        host: this.redis.host,
        port: this.redis.port,
      },
    });
  },
};

// Validate on load
try {
  config.validate();
  config.print();
} catch (error) {
  logger.error('Configuration validation failed:', error);
  process.exit(1);
}

module.exports = config;
```

---

## Phase 2: Error Handling Refactoring

### Current Issues
- Generic error messages
- No error classification
- Inconsistent error responses
- No error tracking

### Improvements

**Create: `src/utils/errors.js`**
```javascript
class AppError extends Error {
  constructor(message, statusCode = 500, isOperational = true) {
    super(message);
    this.name = this.constructor.name;
    this.statusCode = statusCode;
    this.isOperational = isOperational;
    this.timestamp = new Date().toISOString();
    Error.captureStackTrace(this, this.constructor);
  }
}

class ValidationError extends AppError {
  constructor(message, field = null) {
    super(message, 400);
    this.field = field;
  }
}

class AuthenticationError extends AppError {
  constructor(message = 'Authentication failed') {
    super(message, 401);
  }
}

class AuthorizationError extends AppError {
  constructor(message = 'Insufficient permissions') {
    super(message, 403);
  }
}

class NotFoundError extends AppError {
  constructor(resource = 'Resource') {
    super(`${resource} not found`, 404);
  }
}

class RateLimitError extends AppError {
  constructor(retryAfter = 60) {
    super('Rate limit exceeded', 429);
    this.retryAfter = retryAfter;
  }
}

class BlockchainError extends AppError {
  constructor(message, originalError = null) {
    super(message, 503);
    this.originalError = originalError;
  }
}

class CacheError extends AppError {
  constructor(message, originalError = null) {
    super(message, 500, false);
    this.originalError = originalError;
  }
}

module.exports = {
  AppError,
  ValidationError,
  AuthenticationError,
  AuthorizationError,
  NotFoundError,
  RateLimitError,
  BlockchainError,
  CacheError,
};
```

**Create: `src/middleware/errorHandler.js`**
```javascript
const logger = require('../utils/logger');
const { AppError } = require('../utils/errors');

function errorHandler(err, req, res, next) {
  // Log error
  logger.error('Error occurred:', {
    name: err.name,
    message: err.message,
    statusCode: err.statusCode || 500,
    path: req.path,
    method: req.method,
    ip: req.ip,
    stack: err.stack,
  });

  // Operational errors - send detailed message
  if (err.isOperational) {
    return res.status(err.statusCode || 500).json({
      success: false,
      error: err.name,
      message: err.message,
      ...(err.field && { field: err.field }),
      ...(err.retryAfter && { retryAfter: err.retryAfter }),
      timestamp: err.timestamp || new Date().toISOString(),
    });
  }

  // Programming or unknown errors - send generic message
  res.status(500).json({
    success: false,
    error: 'Internal Server Error',
    message: 'An unexpected error occurred',
    timestamp: new Date().toISOString(),
  });
}

function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    error: 'Not Found',
    message: `Route ${req.method} ${req.path} not found`,
    timestamp: new Date().toISOString(),
  });
}

module.exports = {
  errorHandler,
  notFoundHandler,
};
```

---

## Phase 3: Service Layer Refactoring

### Current Issues
- Services mixed with business logic
- Hard to test
- No dependency injection
- Tight coupling

### Improvements

**Create: `src/services/BaseService.js`**
```javascript
const logger = require('../utils/logger');

class BaseService {
  constructor(serviceName) {
    this.serviceName = serviceName;
    this.logger = logger;
  }

  logInfo(message, meta = {}) {
    this.logger.info(`[${this.serviceName}] ${message}`, meta);
  }

  logError(message, error, meta = {}) {
    this.logger.error(`[${this.serviceName}] ${message}`, {
      error: error.message,
      stack: error.stack,
      ...meta,
    });
  }

  logWarn(message, meta = {}) {
    this.logger.warn(`[${this.serviceName}] ${message}`, meta);
  }

  async executeWithRetry(fn, maxRetries = 3, delay = 1000) {
    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        return await fn();
      } catch (error) {
        if (attempt === maxRetries) {
          throw error;
        }
        this.logWarn(`Attempt ${attempt} failed, retrying...`, {
          error: error.message,
        });
        await this.sleep(delay * attempt);
      }
    }
  }

  sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  withTimeout(promise, timeoutMs, errorMessage = 'Operation timeout') {
    return Promise.race([
      promise,
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error(errorMessage)), timeoutMs)
      ),
    ]);
  }
}

module.exports = BaseService;
```

---

## Phase 4: Testing Infrastructure

### Improvements

**Create: `tests/unit/config.test.js`**
```javascript
const config = require('../../src/config');

describe('Configuration', () => {
  it('should load server configuration', () => {
    expect(config.server.port).toBeGreaterThan(0);
    expect(config.server.env).toBeDefined();
  });

  it('should validate configuration', () => {
    expect(() => config.validate()).not.toThrow();
  });

  it('should identify environment', () => {
    if (process.env.NODE_ENV === 'production') {
      expect(config.isProduction()).toBe(true);
    } else {
      expect(config.isDevelopment()).toBe(true);
    }
  });
});
```

---

## Implementation Plan

### Step 1: Create Config Module
```powershell
# Create config directory
New-Item -ItemType Directory -Force -Path src/config

# Create config file
# (Copy the config/index.js code above)
```

### Step 2: Create Error Classes
```powershell
# Update utils/errors.js
# (Copy the errors.js code above)
```

### Step 3: Update Error Middleware
```powershell
# Update middleware/errorHandler.js
# (Copy the errorHandler.js code above)
```

### Step 4: Refactor Services
```powershell
# Create BaseService
# Update web3Service, cacheService to extend BaseService
```

### Step 5: Update Server.js
Replace environment variable access with config module:
```javascript
const config = require('./config');

// Old: process.env.PORT
// New: config.server.port
```

### Step 6: Add Tests
```powershell
# Install testing framework
npm install --save-dev jest supertest

# Create tests directory
New-Item -ItemType Directory -Force -Path tests/unit

# Add test scripts to package.json
```

## Benefits After Refactoring

1. **Better Configuration Management**
   - Centralized configuration
   - Type validation
   - Clear defaults
   - Easy testing

2. **Improved Error Handling**
   - Consistent error responses
   - Better error tracking
   - Meaningful error messages
   - Proper HTTP status codes

3. **Enhanced Maintainability**
   - Separation of concerns
   - Easier to test
   - Better code organization
   - Reduced coupling

4. **Scalability**
   - Easier to add features
   - Better performance monitoring
   - Simplified deployment
   - Better debugging

## Next Steps

After refactoring:
1. Write unit tests for all modules
2. Add integration tests
3. Set up CI/CD pipeline
4. Implement performance monitoring
5. Add API documentation with Swagger
