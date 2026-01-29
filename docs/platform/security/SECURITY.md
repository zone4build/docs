# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in the Zone4Food platform, please report it to our security team:

**Email:** security@zone4food.com (recommended)  
**Alternative:** Create a private security advisory on GitHub

### What to Include

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if available)

### Response Time

- **Initial response:** Within 48 hours
- **Status update:** Within 7 days
- **Fix timeline:** Depends on severity (see below)

## Severity Levels

### Critical (Fix within 24-48 hours)
- Remote code execution
- Authentication bypass
- Exposed credentials in public repositories
- SQL injection
- Privilege escalation

### High (Fix within 1 week)
- Cross-site scripting (XSS)
- CSRF vulnerabilities
- Insecure direct object references
- Missing access controls

### Medium (Fix within 1 month)
- Information disclosure
- Missing security headers
- Weak cryptography
- Rate limiting issues

### Low (Fix within 3 months)
- Minor configuration issues
- Non-critical information leakage

## Security Best Practices

### For Developers

#### 1. Credential Management

**✅ DO:**
- Use environment variables for ALL secrets
- Use cryptographically secure random tokens (min 32 chars)
- Rotate credentials quarterly
- Use different credentials per environment
- Store secrets in secure secret management systems (Vault, AWS Secrets Manager)

**❌ DON'T:**
- Commit secrets to version control
- Use weak or predictable passwords
- Reuse production credentials in development
- Share credentials via email or chat
- Use default or placeholder credentials in production

#### 2. Configuration Files

**✅ DO:**
- Add sensitive config files to `.gitignore`
- Create `.example` template files
- Document all required configuration
- Validate configuration at startup

**❌ DON'T:**
- Commit files with actual credentials
- Trust configuration without validation
- Use hard-coded values in source code

#### 3. API Security

**✅ DO:**
- Implement rate limiting
- Use CORS whitelists (never `origin: true`)
- Add security headers (Helmet)
- Validate all user input
- Log security events
- Use HTTPS in production

**❌ DON'T:**
- Trust client-side validation
- Expose internal error details
- Accept requests from any origin
- Skip authentication on "internal" endpoints

#### 4. Dependencies

**✅ DO:**
- Run `npm audit` regularly
- Update dependencies promptly
- Review security advisories
- Use lock files (`package-lock.json`)

**❌ DON'T:**
- Ignore security warnings
- Use deprecated packages
- Skip dependency updates

### For Operators

#### 1. Production Deployment

**✅ DO:**
- Use separate credentials per environment
- Implement network-level security (VPN, private subnets)
- Enable audit logging
- Monitor for suspicious activity
- Use encrypted connections (TLS/SSL)
- Implement least-privilege access

**❌ DON'T:**
- Expose services directly to internet
- Disable security features for "performance"
- Use development credentials in production
- Run services as root/admin

#### 2. Incident Response

**✅ DO:**
- Have an incident response plan
- Document all incidents
- Rotate compromised credentials immediately
- Analyze root cause
- Notify affected users if required

**❌ DON'T:**
- Ignore security alerts
- Delay incident response
- Skip post-incident analysis

## Recent Security Improvements

### January 2026 - Config-API Security Hardening

**Changes:**
- ✅ Removed hardcoded default tokens
- ✅ Enforced environment variable requirement
- ✅ Added token strength validation (min 32 chars)
- ✅ Implemented strict CORS whitelisting
- ✅ Added rate limiting (100 req/min)
- ✅ Implemented input validation
- ✅ Added comprehensive audit logging
- ✅ Added security headers via Helmet
- ✅ Updated `.gitignore` for secret files

**Impact:** Addressed critical vulnerabilities found in security audit.

## Credential Rotation Schedule

| Credential Type | Rotation Frequency | Last Rotation | Next Due |
|----------------|-------------------|---------------|----------|
| Config-API Tokens | Quarterly | TBD | TBD |
| Database Passwords | Quarterly | TBD | TBD |
| Keycloak Secrets | Quarterly | TBD | TBD |
| API Keys (Twilio, AWS) | Annually | TBD | TBD |
| SSL/TLS Certificates | Before expiry | TBD | TBD |

**Note:** Update this table after each rotation.

## Compliance

### Data Protection

- **GDPR Compliance:** Requires encryption of personal data, access controls, audit logging
- **PCI-DSS:** If processing payments, requires secure credential storage
- **SOC 2:** Requires comprehensive security controls

### Current Status

⚠️ **In Progress**: Security hardening underway. Not yet fully compliant with enterprise security standards.

**Next Steps:**
1. Complete credential rotation
2. Implement enterprise secret management
3. Add comprehensive monitoring
4. Complete security testing
5. External security audit

## Security Checklist

Use this checklist before production deployment:

### Configuration
- [ ] All secrets moved to environment variables
- [ ] No credentials in version control
- [ ] Unique credentials per environment
- [ ] Strong tokens (min 32 characters)
- [ ] `.gitignore` configured correctly

### Authentication
- [ ] Required environment variables validated
- [ ] Token strength validated
- [ ] CORS whitelist configured
- [ ] Rate limiting enabled
- [ ] Security headers enabled

### Monitoring
- [ ] Audit logging enabled
- [ ] Log monitoring configured
- [ ] Alerting for failed auth attempts
- [ ] Regular security log reviews

### Network
- [ ] HTTPS enforced
- [ ] Services on private network
- [ ] Firewall configured
- [ ] VPN access only (if applicable)

### Process
- [ ] Incident response plan documented
- [ ] Credential rotation schedule defined
- [ ] Security training completed
- [ ] Regular security audits scheduled

## Resources

### Tools

- **Token Generation:** `openssl rand -hex 32`
- **Password Manager:** 1Password, LastPass, Bitwarden
- **Secret Management:** HashiCorp Vault, AWS Secrets Manager, Azure Key Vault
- **Security Scanning:** `npm audit`, Snyk, Dependabot

### Documentation

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Node.js Security Best Practices](https://nodejs.org/en/docs/guides/security/)
- [Fastify Security](https://www.fastify.io/docs/latest/Guides/Recommendations/#security)

## Contact

**Security Team:** security@zone4food.com  
**On-call:** See internal runbook

---

**Last Updated:** January 14, 2026  
**Version:** 1.0
