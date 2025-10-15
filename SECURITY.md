# Security Policy

## Secure Software Development Lifecycle (SDLC)

This project follows secure SDLC practices:

### 1. Requirements Phase
- Security requirements defined upfront
- Threat modeling performed
- Risk assessment completed

### 2. Design Phase
- Secure architecture design
- API key authentication mechanism
- Rate limiting strategy
- Data encryption in transit

### 3. Implementation Phase
- Secure coding practices
- Input validation and sanitization
- Error handling without information leakage
- Dependency vulnerability scanning

### 4. Testing Phase
- Security testing
- Rate limit testing
- API key validation testing
- Error handling verification

### 5. Deployment Phase
- Docker security best practices
- Kubernetes security policies
- Environment variable management
- Secret management

### 6. Maintenance Phase
- Regular dependency updates
- Security patch management
- Log monitoring
- Incident response

## Security Features

### Authentication & Authorization
- ✅ API key-based authentication
- ✅ SHA-256 hashed key storage
- ✅ Configurable key expiration
- ✅ Key revocation mechanism

### Rate Limiting & DoS Protection
- ✅ Token-bucket rate limiting
- ✅ Redis-backed rate limiting
- ✅ Per-IP and per-key limits
- ✅ Configurable limits

### Data Security
- ✅ HTTPS enforcement (production)
- ✅ Secure headers (Helmet.js)
- ✅ CORS configuration
- ✅ Input validation
- ✅ No sensitive data in logs

### Infrastructure Security
- ✅ Non-root Docker user
- ✅ Minimal Docker image
- ✅ Environment-based secrets
- ✅ Resource limits
- ✅ Health checks

## Threat Model

### Identified Threats

1. **Unauthorized Access**
   - Mitigation: API key authentication
   
2. **Denial of Service**
   - Mitigation: Rate limiting, resource limits
   
3. **Injection Attacks**
   - Mitigation: Input validation, sanitization
   
4. **Information Disclosure**
   - Mitigation: Secure error handling, no stack traces in production
   
5. **Man-in-the-Middle**
   - Mitigation: HTTPS enforcement
   
6. **API Key Theft**
   - Mitigation: Hashed storage, revocation mechanism

## Reporting Security Vulnerabilities

If you discover a security vulnerability:

1. **DO NOT** create a public GitHub issue
2. Email: security@example.com
3. Include:
   - Description of vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

We will:
- Acknowledge receipt within 24 hours
- Provide a fix timeline within 72 hours
- Credit you (if desired) when fixed

## Security Best Practices for Deployment

### Production Checklist

- [ ] Use HTTPS with valid SSL certificate
- [ ] Set `NODE_ENV=production`
- [ ] Use strong API keys
- [ ] Configure rate limits appropriately
- [ ] Enable Redis password authentication
- [ ] Set restrictive CORS origins
- [ ] Use reverse proxy (nginx)
- [ ] Enable logging and monitoring
- [ ] Regular backups
- [ ] Update dependencies regularly
- [ ] Use secrets management (Kubernetes secrets, AWS Secrets Manager, etc.)
- [ ] Implement network policies
- [ ] Enable audit logging
- [ ] Configure firewall rules

### Environment Variables Security

Never commit:
- `.env` files
- API keys
- Passwords
- Private keys

Use:
- Environment variables
- Kubernetes secrets
- AWS Secrets Manager
- HashiCorp Vault

## Compliance

This application is designed with the following standards in mind:

- **OWASP Top 10** - Addresses common web vulnerabilities
- **GDPR** - No personal data stored (if configured correctly)
- **SOC 2** - Logging and access control
- **PCI DSS** - Secure data handling (if processing payments)

## Security Updates

Subscribe to security advisories:
- GitHub Security Advisories
- npm audit
- Snyk vulnerability database

## Audit Log

All API requests are logged with:
- Timestamp
- IP address
- API key ID
- Endpoint accessed
- Response status
- Rate limit usage

Logs are stored in `logs/combined.log`

## Penetration Testing

Recommended penetration testing areas:
- API key authentication bypass
- Rate limit bypass
- Input validation
- Error handling
- CORS configuration
- Dependency vulnerabilities

## Third-Party Dependencies

Regular security audits of dependencies:

```bash
# Check for vulnerabilities
npm audit

# Fix vulnerabilities
npm audit fix

# Force fix (may break compatibility)
npm audit fix --force
```

## Container Security

Docker image security:

```bash
# Scan image for vulnerabilities
docker scan blockchain-viewer:latest

# Or use Trivy
trivy image blockchain-viewer:latest
```

## Incident Response Plan

In case of security incident:

1. **Detect**: Monitor logs and alerts
2. **Contain**: Revoke compromised API keys
3. **Investigate**: Analyze logs and access patterns
4. **Remediate**: Patch vulnerabilities
5. **Recover**: Restore services
6. **Review**: Post-mortem analysis

## Security Contacts

- Security Lead: [Your Name]
- Email: security@example.com
- Emergency: [Phone Number]

---

Last Updated: October 15, 2025
