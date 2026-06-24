# Day 005 — Azure Key Vault

> **Series:** 1 Azure Service a Day | **Category:** Security | **Difficulty:** Intermediate

---

## Service Overview

**Azure Key Vault** is Azure's managed secrets, keys, and certificate service. It centralises the storage of sensitive configuration — database connection strings, API keys, TLS certificates, and encryption keys — removing secrets from application code, config files, and pipelines. Key Vault integrates natively with Managed Identity, enabling passwordless access patterns across the Azure ecosystem.

### Why This Matters Architecturally

Key Vault is a **non-negotiable** component in any secure Azure architecture. Every application that stores a secret in an environment variable, app setting, or config file is creating a security risk. Introducing Key Vault is one of the highest-value, lowest-disruption security improvements an architect can drive — and it unblocks compliance conversations around secret rotation, audit trails, and access governance.

---

## Core Concepts

| Concept | Description |
|---------|-------------|
| **Secrets** | Arbitrary key-value pairs (connection strings, API keys, passwords) |
| **Keys** | Cryptographic keys for encryption/decryption and signing; can be HSM-backed |
| **Certificates** | TLS/SSL certificate lifecycle management with auto-renewal |
| **Access Policies** (legacy) | Vault-level RBAC model — being deprecated |
| **RBAC** | Azure RBAC for Key Vault — recommended model |
| **Soft Delete** | Deleted vault/secrets recoverable for 7–90 days |
| **Purge Protection** | Prevents permanent deletion even by admins during retention period |

---

## Vault vs. Managed HSM

| Feature | Key Vault Standard | Key Vault Premium | Managed HSM |
|---------|-------------------|-------------------|------------|
| Secrets & Certs | ✅ | ✅ | ❌ |
| Software keys | ✅ | ✅ | ✅ |
| HSM-backed keys | ❌ | ✅ | ✅ (dedicated) |
| FIPS 140-2 Level | Level 1 | Level 3 | Level 3 (dedicated) |
| Use Case | Most workloads | Keys requiring HSM | Regulated (PCI, FIPS strict) |

> **Recommendation**: Key Vault Premium for any workload handling encryption keys. Standard for secrets-only. Managed HSM only for strict compliance requirements.

---

## RBAC Roles

| Role | Permissions | Assign To |
|------|------------|-----------|
| **Key Vault Administrator** | Full control | Vault admins only |
| **Key Vault Secrets Officer** | Create, update, delete secrets | CI/CD service principals |
| **Key Vault Secrets User** | Read secrets | Application managed identities |
| **Key Vault Certificates Officer** | Manage certificates | Certificate management service principals |
| **Key Vault Crypto Officer** | Manage keys | Encryption key management principals |
| **Key Vault Crypto User** | Use keys for encrypt/decrypt/sign | Application managed identities |

> Always prefer **Secrets User** over **Secrets Officer** for application identities. Read-only access to secrets is the correct default.

---

## Architectural Patterns

### Pattern 1 — One Vault Per Environment (Recommended)

```
kv-myapp-dev-aue-001    → dev environment secrets
kv-myapp-test-aue-001   → test environment secrets  
kv-myapp-prod-aue-001   → production secrets (tightest RBAC)
```

Separation prevents accidental cross-environment secret access and simplifies RBAC.

### Pattern 2 — Shared Platform Vault

A single vault managed by the platform team holding cross-workload secrets (shared service credentials, PKI roots). Individual application vaults hold app-specific secrets. Reduces vault sprawl in large organisations.

### Pattern 3 — Key Vault References in App Service / Function Apps

Applications reference secrets via URI rather than storing values:

```
# In App Service Application Settings:
DatabasePassword: @Microsoft.KeyVault(SecretUri=https://kv-myapp-prod.vault.azure.net/secrets/db-password/)

# App Service resolves this at runtime using its Managed Identity
# No secret ever leaves Key Vault
```

---

## Secret Rotation Strategy

Key Vault Event Grid integration enables automated rotation:

1. Rotation function triggered by `SecretNearExpiry` event
2. Function generates new credential against external service
3. New secret version stored in Key Vault
4. Applications transparently pick up new version on next access

---

## Security & Governance Considerations

- **Enable soft delete**: Mandatory (now default). Set 90-day retention for production
- **Enable purge protection**: Prevents permanent deletion — critical for compliance
- **Private Endpoints**: Disable public network access in production
- **Diagnostic logs**: Send `AuditEvent` and `AzurePolicyEvaluationDetails` to Log Analytics
- **No access policies**: Migrate to Azure RBAC — more granular, auditable, and aligned with Azure IAM
- **Secret expiry dates**: Always set expiry on secrets to enforce rotation discipline
- **No wildcard RBAC**: Assign **Secrets User** (not **Key Vault Administrator**) to application identities

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| Access model | Access Policies | Azure RBAC | **RBAC** — more granular, auditable |
| SKU | Standard | Premium | **Premium** if using encryption keys |
| Network | Public | Private Endpoints | **Private** in production |
| Vault per workload | Shared vault | Dedicated vault | **Dedicated** per workload per env |
| Rotation | Manual | Event-driven automation | **Automated** for credentials |

---

## Deployment

```bash
az deployment group create \
  --resource-group rg-security-prod-aue-001 \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

---

## Official Documentation

- [Key Vault Overview](https://learn.microsoft.com/en-us/azure/key-vault/general/overview)
- [Key Vault RBAC](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-guide)
- [App Service Key Vault References](https://learn.microsoft.com/en-us/azure/app-service/app-service-key-vault-references)
- [Secret Rotation](https://learn.microsoft.com/en-us/azure/key-vault/secrets/tutorial-rotation)
- [Security Baseline](https://learn.microsoft.com/en-us/security/benchmark/azure/baselines/key-vault-security-baseline)

---

*← [Day 004 — App Service](../day-004-azure-app-service/) | [Back to Index](../../README.md) | Next: Day 006 — Azure SQL Database (coming soon) →*
