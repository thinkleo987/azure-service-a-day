# Day 003 — Azure Storage Account

> **Series:** 1 Azure Service a Day | **Category:** Storage | **Difficulty:** Beginner

---

## Service Overview

**Azure Storage Account** is the foundational storage service in Azure, offering four storage services under a single account: **Blob Storage** (objects), **File Storage** (SMB/NFS shares), **Queue Storage** (messaging), and **Table Storage** (NoSQL key-value). It underpins dozens of Azure services — diagnostic logs, boot diagnostics, function app state, and static websites all depend on it.

### Why This Matters Architecturally

Storage accounts appear in virtually every Azure workload. Their configuration choices — redundancy, access tier, network exposure, and encryption — have direct security, cost, and compliance implications. A Principal Consultant must be fluent in these trade-offs to advise clients confidently.

---

## Storage Account Types

| Type | Use Case | Supported Services |
|------|----------|-------------------|
| **Standard GPv2** | Most workloads — blob, file, queue, table | All four services |
| **Premium Block Blobs** | Low-latency blob I/O (databases, analytics) | Blob only |
| **Premium File Shares** | High-performance SMB/NFS file shares | File only |
| **Premium Page Blobs** | Unmanaged VM disks | Page blobs only |

> **Default recommendation**: Standard GPv2 with LRS or ZRS for most workloads. Upgrade only when performance benchmarks justify it.

---

## Redundancy Options

| Redundancy | Copies | Scope | SLA | Use Case |
|-----------|--------|-------|-----|----------|
| **LRS** | 3 | Single datacenter | 99.9% | Dev/test, cost-sensitive |
| **ZRS** | 3 | Across zones in one region | 99.9% | Production, zone failure tolerance |
| **GRS** | 6 | Two regions | 99.9% | DR requirements |
| **GZRS** | 6 | Zones + two regions | 99.99% | Mission-critical |

> **Enterprise default**: ZRS for production (zone redundancy without the cost of geo-replication). Use GZRS for compliance or RPO requirements.

---

## Access Tiers

| Tier | Storage Cost | Access Cost | Best For |
|------|-------------|------------|---------|
| **Hot** | Higher | Lower | Frequently accessed data |
| **Cool** | Lower | Higher | Infrequently accessed (30+ days) |
| **Cold** | Lower still | Higher | Rarely accessed (90+ days) |
| **Archive** | Lowest | Highest + rehydration delay | Compliance archiving (180+ days) |

Lifecycle management policies can automatically tier data based on last-modified date.

---

## Architectural Patterns

### Pattern 1 — One Storage Account Per Workload
Provides blast radius isolation. Each workload's storage failure or misconfiguration stays contained. Enables workload-specific access policies.

### Pattern 2 — Shared Storage Account (Anti-pattern for Prod)
Acceptable for dev environments. Problematic in production because:
- A single account's IOPS/throughput limits can be hit
- RBAC and network rules become complex and collision-prone
- Blast radius expands

### Pattern 3 — Hierarchical Namespace (ADLS Gen2)
Enable Hierarchical Namespace for data lake scenarios (Azure Synapse, Databricks, Azure ML). This transforms Blob Storage into Azure Data Lake Storage Gen2 with POSIX-compatible ACLs.

---

## Security & Governance Considerations

- **Disable public blob access**: Set `allowBlobPublicAccess: false` unless you explicitly need it
- **Require HTTPS**: Always set `supportsHttpsTrafficOnly: true`
- **Minimum TLS 1.2**: Enforce `minimumTlsVersion: 'TLS1_2'`
- **Private Endpoints**: Connect storage to your VNet — disable public network access in production
- **Managed Identity access**: Use RBAC (Storage Blob Data Reader/Contributor) over access keys wherever possible
- **Soft delete**: Enable for blob and container-level soft delete with 7–30 day retention
- **Versioning**: Enable for critical data to protect against overwrites

---

## Cost Optimisation

1. Lifecycle management policies — auto-tier blobs to Cool/Archive
2. Reserved capacity — commit 1 or 3 years for predictable savings
3. Blob inventory reports — identify unused or stale data
4. Right-size redundancy — LRS for dev, ZRS for prod (avoid GRS unless DR is required)

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| Redundancy | LRS | ZRS | **ZRS** for production |
| Network access | Public | Private Endpoints | **Private Endpoints** in prod |
| Auth | Access keys | Managed Identity + RBAC | **Managed Identity** always |
| Hierarchical NS | Off | On (ADLS Gen2) | **On** for analytics workloads |

---

## Deployment

```bash
az deployment group create \
  --resource-group rg-data-prod-aue-001 \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

---

## Official Documentation

- [Storage Account Overview](https://learn.microsoft.com/en-us/azure/storage/common/storage-account-overview)
- [Storage Redundancy](https://learn.microsoft.com/en-us/azure/storage/common/storage-redundancy)
- [Security Baseline for Storage](https://learn.microsoft.com/en-us/security/benchmark/azure/baselines/storage-security-baseline)
- [Lifecycle Management](https://learn.microsoft.com/en-us/azure/storage/blobs/lifecycle-management-overview)

---

*← [Day 002 — Virtual Network](../day-002-virtual-network/) | [Back to Index](../../README.md) | Next: [Day 004 — App Service](../day-004-azure-app-service/) →*
