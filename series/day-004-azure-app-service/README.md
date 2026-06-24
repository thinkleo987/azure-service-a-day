# Day 004 — Azure App Service

> **Series:** 1 Azure Service a Day | **Category:** Compute | **Difficulty:** Intermediate

---

## Service Overview

**Azure App Service** is a fully managed platform-as-a-service (PaaS) for hosting web applications, REST APIs, and mobile backends. It abstracts away the underlying infrastructure, OS patching, and runtime management — letting teams focus on application code. It supports .NET, Java, Node.js, Python, PHP, and Ruby, with both Linux and Windows hosting.

### Why This Matters Architecturally

App Service sits at the intersection of developer productivity and platform governance. As an architect, the key decisions are around isolation (shared vs. dedicated plans), network integration, identity-based secrets management, and autoscaling boundaries. Getting these wrong creates security exposure or cost surprises at scale.

---

## Core Concepts

| Concept | Description |
|---------|-------------|
| **App Service Plan** | The compute resource (CPU, RAM, instance count) shared by one or more apps |
| **App Service** | The web app or API running on a plan |
| **Deployment Slots** | Staging environments with swap capability for zero-downtime deployments |
| **VNet Integration** | Outbound VNet connectivity — app calls out through a private subnet |
| **Private Endpoints** | Inbound private connectivity — app only accessible via private IP |
| **Managed Identity** | App authenticates to Azure services without storing credentials |

---

## App Service Plan SKUs

| Tier | vCores | RAM | Auto-scale | VNet Integration | Slots | Use Case |
|------|--------|-----|------------|-----------------|-------|---------|
| **Free/Shared** | Shared | Shared | No | No | No | Dev/test only |
| **Basic** | 1–4 | 1.75–7 GB | No | No | 3 | Dev/test |
| **Standard** | 1–4 | 1.75–7 GB | Yes (10 instances) | Yes | 5 | Production workloads |
| **Premium v3** | 2–8 | 8–32 GB | Yes (30 instances) | Yes | 20 | High-scale production |
| **Isolated v2** | 2–8 | 8–32 GB | Yes (100 instances) | Dedicated VNet | 20 | Regulated/compliance |

> **Recommendation**: P1v3 or P2v3 for most production workloads. Isolated v2 only for compliance requirements (PCI-DSS, HIPAA isolation).

---

## Architectural Patterns

### Pattern 1 — Standard App Service with VNet Integration + Private Endpoint

The most common enterprise pattern:
- Private Endpoint for inbound traffic (no public exposure)
- VNet Integration for outbound traffic (reach databases, Key Vault privately)
- Application Gateway or Azure Front Door in front for WAF and global routing

```
Internet → Azure Front Door (WAF) → Private Endpoint → App Service
App Service → VNet Integration → Private Subnet → Key Vault / Database
```

### Pattern 2 — App Service Environment v3 (ASEv3)

For regulated industries. The entire App Service plan runs inside your VNet. Highest isolation, highest cost. Required for:
- PCI-DSS level 1
- Workloads needing dedicated outbound IPs
- Air-gapped environments

### Pattern 3 — Multi-slot Blue/Green Deployment

Standard (5 slots) or Premium (20 slots) enables:
- Deploy to staging slot → validate → swap to production
- Swap is instantaneous (DNS redirect)
- Auto-swap on successful deployment (with health checks)

---

## Deployment Slots Strategy

| Slot | Purpose | Traffic |
|------|---------|---------|
| `production` | Live app | 100% (after swap) |
| `staging` | Validated release candidate | 0% (swap target) |
| `canary` | Gradual traffic shifting | 5–10% (A/B testing) |

Traffic splitting between slots enables canary releases and A/B tests without infrastructure changes.

---

## Security & Governance Considerations

- **Disable FTP**: Set `ftpsState: 'Disabled'` — legacy protocol, unnecessary attack surface
- **HTTPS only**: `httpsOnly: true`
- **Minimum TLS 1.2**: `minTlsVersion: '1.2'`
- **Managed Identity**: Assign system-assigned identity; use it to pull secrets from Key Vault
- **No public inbound**: Use Private Endpoints — restrict public access entirely
- **Authentication**: Enable Easy Auth (Microsoft Entra ID) for internal apps
- **Health check path**: Configure `/health` endpoint for intelligent load balancing and autoscaling

---

## Configuration Best Practices

Never store secrets in App Settings (they appear in Azure Portal in plaintext to anyone with Contributor). Instead:

```json
// ❌ Bad — secret in plaintext
"ConnectionStrings__Db": "Server=...;Password=secret123"

// ✅ Good — Key Vault reference
"ConnectionStrings__Db": "@Microsoft.KeyVault(SecretUri=https://kv-myapp-prod.vault.azure.net/secrets/db-connection/)"
```

The app's Managed Identity must have `Key Vault Secrets User` role on the vault.

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| Plan tier | Standard | Premium v3 | **P1v3** for production — better perf/cost |
| Network isolation | Public | Private Endpoints + VNet Int | **Private** in all production |
| Secrets | App Settings | Key Vault References | **Key Vault** always |
| Deployment | FTP / ZIP | GitHub Actions / ADO | **CI/CD pipeline** |
| OS | Windows | Linux | **Linux** — cheaper, better container support |

---

## Deployment

```bash
az deployment group create \
  --resource-group rg-myapp-prod-aue-001 \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

---

## Official Documentation

- [App Service Overview](https://learn.microsoft.com/en-us/azure/app-service/overview)
- [App Service Plan](https://learn.microsoft.com/en-us/azure/app-service/overview-hosting-plans)
- [VNet Integration](https://learn.microsoft.com/en-us/azure/app-service/overview-vnet-integration)
- [Deployment Slots](https://learn.microsoft.com/en-us/azure/app-service/deploy-staging-slots)
- [Key Vault References](https://learn.microsoft.com/en-us/azure/app-service/app-service-key-vault-references)

---

*← [Day 003 — Storage Account](../day-003-storage-account/) | [Back to Index](../../README.md) | Next: [Day 005 — Key Vault](../day-005-azure-key-vault/) →*
