# Day 001 — Azure Resource Groups

> **Series:** 1 Azure Service a Day | **Category:** Governance & Organisation | **Difficulty:** Beginner

---

## Service Overview

**Azure Resource Groups** are logical containers that hold related Azure resources. Every resource deployed to Azure must reside in a resource group. They are the fundamental unit of **lifecycle management**, **access control**, and **cost allocation** in Azure.

### Why This Matters Architecturally

From a Principal Consultant perspective, resource group design is one of the most consequential early decisions in an Azure adoption. Poor grouping creates friction at every subsequent layer — billing, RBAC, automation, and decommissioning. Getting this right establishes the governance foundation everything else builds on.

---

## Core Concepts

| Concept | Description |
|---------|-------------|
| **Logical container** | Groups resources by lifecycle, not by type |
| **Region placement** | The RG metadata lives in a region; resources can span regions |
| **Lifecycle coupling** | Deleting an RG deletes all resources within it |
| **RBAC boundary** | Permissions assigned at RG level inherit to all child resources |
| **Tagging anchor** | Tags applied to an RG can be inherited by child resources via Policy |

---

## Architectural Patterns

### Pattern 1 — Lifecycle-Based Grouping (Recommended)
Group resources that are **deployed, scaled, and decommissioned together**.

```
rg-networking-prod-australiaeast
rg-appservice-prod-australiaeast
rg-data-prod-australiaeast
rg-monitoring-prod-australiaeast
```

### Pattern 2 — Environment-Isolated Grouping
Each environment (dev/test/prod) gets its own set of resource groups. Enables clean RBAC separation and independent lifecycle management.

```
rg-<workload>-dev-<region>
rg-<workload>-test-<region>
rg-<workload>-prod-<region>
```

### Pattern 3 — Shared Services Resource Group
Centralised resources (Key Vault, Container Registry, Log Analytics) that are consumed by multiple workloads live in a dedicated shared services RG with tightly controlled access.

```
rg-sharedservices-prod-australiaeast
```

---

## Naming Convention

Adopt a consistent naming convention from Day 1. Microsoft recommends, and enterprise best practice reinforces:

```
rg-<workload>-<environment>-<region>-<instance>

Examples:
rg-ecommerce-prod-aue-001
rg-identity-shared-aue-001
rg-networking-hub-aue-001
```

Reference: [Azure Naming Conventions — CAF](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)

---

## Security & Governance Considerations

- **Resource Locks**: Apply `CanNotDelete` locks to production resource groups to prevent accidental deletion.
- **RBAC**: Assign roles at the RG level using the principle of least privilege. Avoid Owner at RG scope in production.
- **Azure Policy**: Assign policies at RG scope for granular control (e.g., enforce tagging, restrict VM SKUs).
- **Tagging Strategy**: Enforce mandatory tags via Policy — `CostCentre`, `Environment`, `Owner`, `WorkloadName`.

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| Grouping strategy | By resource type | By lifecycle | **Lifecycle** — simpler governance |
| Environment isolation | Same subscription, different RGs | Separate subscriptions | **Subscriptions** for prod; RGs for dev/test |
| Region strategy | One RG per region | Multi-region RG | **One per region** — aligns with Azure control plane |

---

## Deployment

### Bicep
```bash
az deployment sub create \
  --location australiaeast \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

### Terraform
```bash
cd code/terraform
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply
```

---

## Official Documentation

- [Azure Resource Groups Overview](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/manage-resource-groups-portal)
- [CAF — Resource Organisation](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-setup-guide/organize-resources)
- [Naming & Tagging Conventions](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)

---

*← [Back to Series Index](../../README.md) | Next: [Day 002 — Azure Virtual Network](../day-002-virtual-network/) →*
