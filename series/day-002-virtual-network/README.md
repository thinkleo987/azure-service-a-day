# Day 002 — Azure Virtual Network (VNet)

> **Series:** 1 Azure Service a Day | **Category:** Networking | **Difficulty:** Beginner

---

## Service Overview

**Azure Virtual Network (VNet)** is the fundamental networking primitive in Azure. It provides an isolated, private network space within Azure where you control IP address ranges, subnets, routing, and network security. Every resource that needs network connectivity — VMs, App Services, databases, AKS clusters — ultimately connects through a VNet.

### Why This Matters Architecturally

VNet design decisions made early in a project are among the hardest to reverse. Overlapping address spaces, flat subnet architectures, and missing segmentation are common sources of technical debt that compound as workloads grow. A Principal Consultant must drive these decisions before a single resource is deployed.

---

## Core Concepts

| Concept | Description |
|---------|-------------|
| **Address space** | The CIDR block assigned to the VNet (e.g., `10.0.0.0/16`) |
| **Subnet** | Subdivisions of the VNet address space for resource isolation |
| **NSG** | Network Security Groups — stateful L4 firewall rules at subnet or NIC level |
| **UDR** | User Defined Routes — override default Azure routing (force-tunnel to firewall) |
| **Peering** | Connect two VNets; traffic stays on Microsoft backbone |
| **Service Endpoints** | Extend VNet identity to Azure PaaS services |
| **Private Endpoints** | Bring PaaS services into your VNet with a private IP |

---

## Architectural Patterns

### Pattern 1 — Hub-and-Spoke (Recommended for Enterprise)

The CAF-aligned reference architecture. A central Hub VNet hosts shared services (firewall, DNS, VPN/ExpressRoute). Spoke VNets host workloads and peer to the hub.

```
Hub VNet (10.0.0.0/16)
├── AzureFirewallSubnet      10.0.0.0/26
├── GatewaySubnet            10.0.1.0/27
├── AzureBastionSubnet       10.0.2.0/27
└── ManagementSubnet         10.0.3.0/28

Spoke VNet — App (10.1.0.0/16)
├── AppSubnet                10.1.0.0/24
├── IntegrationSubnet        10.1.1.0/24
└── PrivateEndpointSubnet    10.1.2.0/24

Spoke VNet — Data (10.2.0.0/16)
├── DatabaseSubnet           10.2.0.0/24
└── PrivateEndpointSubnet    10.2.1.0/24
```

### Pattern 2 — Virtual WAN (Large Scale / Multi-Region)
Azure Virtual WAN automates hub routing at scale across multiple regions. Preferred when you have 10+ spoke VNets or multi-region deployments.

### Pattern 3 — Flat Single VNet (Small Workloads Only)
Acceptable for isolated, small-scale workloads. Does not scale to enterprise and makes future segmentation painful.

---

## Subnet Design Principles

1. **Reserve dedicated subnets** for services that require them: `AzureFirewallSubnet`, `GatewaySubnet`, `AzureBastionSubnet`
2. **Separate tiers**: Frontend, application, database, and private endpoint subnets should be isolated
3. **Size generously**: Subnets cannot be resized without impact; plan for 2x expected growth
4. **Delegate subnets** for PaaS service injection (App Service Environment, API Management, Azure NetApp Files)

---

## Security & Governance Considerations

- **NSG per subnet**: Apply NSGs to every subnet; use Application Security Groups for service-aware rules
- **DDoS Protection**: Enable Azure DDoS Network Protection on hub VNets in production
- **Private Endpoints over Service Endpoints**: Prefer Private Endpoints — they provide true network isolation; Service Endpoints only extend VNet identity
- **DNS**: Use Azure Private DNS Zones linked to the hub VNet for consistent PaaS name resolution
- **No public IPs by default**: Enforce via Azure Policy (`Deny-PublicIP`)

---

## IP Address Planning

Plan address spaces **before** deployment. Overlapping CIDRs block peering.

| VNet | CIDR | Purpose |
|------|------|---------|
| Hub | 10.0.0.0/16 | Shared services, firewall, gateway |
| Spoke App | 10.1.0.0/16 | Application workloads |
| Spoke Data | 10.2.0.0/16 | Data tier |
| Spoke Dev | 10.10.0.0/16 | Non-prod environments |
| On-premises | 192.168.0.0/16 | Connected via VPN/ExpressRoute |

> Reserve `10.0.0.0/8` for Azure if you have multiple subscriptions or plan to expand.

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| Topology | Hub-Spoke | Flat VNet | **Hub-Spoke** for any production workload |
| Firewall | Azure Firewall | NSGs only | **Azure Firewall** in hub for centralised inspection |
| PaaS connectivity | Service Endpoints | Private Endpoints | **Private Endpoints** — zero public exposure |
| DNS | Azure default | Custom/Private DNS | **Azure Private DNS Zones** for PaaS resolution |

---

## Deployment

```bash
az deployment group create \
  --resource-group rg-networking-prod-aue-001 \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

---

## Official Documentation

- [Virtual Network Overview](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-overview)
- [Hub-Spoke Topology — CAF](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/hub-spoke)
- [Private Endpoints](https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-overview)
- [Azure Networking Limits](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits#networking-limits)

---

*← [Day 001 — Resource Groups](../day-001-resource-groups/) | [Back to Index](../../README.md) | Next: [Day 003 — Storage Account](../day-003-storage-account/) →*
