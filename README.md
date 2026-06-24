# ☁️ 1 Azure Service a Day

> **A structured learning series by a Principal Consultant & Strategic Cloud Architect**  
> Bridging architectural depth with hands-on implementation — one Azure service at a time.

[![Series Status](https://img.shields.io/badge/Series-Active-brightgreen)](https://github.com/thinkleo987/azure-service-a-day)
[![Days Published](https://img.shields.io/badge/Days%20Published-5-blue)](./series)
[![License](https://img.shields.io/badge/License-MIT-lightgrey)](./LICENSE)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?logo=linkedin)](https://www.linkedin.com/in/thinkleo987)

---

## About This Series

This repository is a **daily deep-dive** into Azure services — designed for IT professionals who want more than surface-level overviews. Each entry covers:

- **Architectural context** — where this service fits in enterprise patterns
- **Design decisions** — trade-offs, SKU choices, integration points
- **Infrastructure as Code** — production-ready Bicep and Terraform samples
- **Security & governance** — identity, networking, and policy considerations
- **Real-world use cases** — patterns from enterprise consulting engagements

Whether you are a **cloud beginner** building your first mental model or a **seasoned architect** looking for a structured reference library, this series meets you where you are.

---

## About the Author

**Principal Consultant | Strategic Cloud Architect**

Specialising in large-scale Azure transformations, cloud operating model design, and enterprise architecture advisory. Helping organisations modernise infrastructure, adopt cloud-native patterns, and build governance frameworks that scale.

> *"Architecture is not about technology — it is about decisions under uncertainty."*

---

## Series Index

| Day | Service | Category | Difficulty | Published |
|-----|---------|----------|------------|-----------|
| [Day 001](./series/day-001-resource-groups/) | Azure Resource Groups | Governance & Organisation | Beginner | ✅ |
| [Day 002](./series/day-002-virtual-network/) | Azure Virtual Network | Networking | Beginner | ✅ |
| [Day 003](./series/day-003-storage-account/) | Azure Storage Account | Storage | Beginner | ✅ |
| [Day 004](./series/day-004-azure-app-service/) | Azure App Service | Compute | Intermediate | ✅ |
| [Day 005](./series/day-005-azure-key-vault/) | Azure Key Vault | Security | Intermediate | ✅ |
| Day 006 | Azure SQL Database | Data | Intermediate | 🔜 |
| Day 007 | Azure Container Registry | Containers | Intermediate | 🔜 |
| Day 008 | Azure Kubernetes Service | Containers | Advanced | 🔜 |
| Day 009 | Azure API Management | Integration | Advanced | 🔜 |
| Day 010 | Azure Monitor | Observability | Intermediate | 🔜 |

---

## Repository Structure

```
azure-service-a-day/
├── README.md                          # You are here
├── CONTRIBUTING.md                    # How to contribute
├── series/
│   ├── day-001-resource-groups/
│   │   ├── README.md                  # Full service deep-dive
│   │   └── code/
│   │       ├── main.bicep             # Bicep deployment
│   │       ├── main.tf                # Terraform deployment
│   │       └── parameters.json        # Parameter file
│   ├── day-002-virtual-network/
│   │   └── ...
│   └── ...
├── templates/
│   └── day-template/                  # Template for new entries
├── docs/                              # GitHub Pages site source
└── .github/
    ├── ISSUE_TEMPLATE/                # Bug & feature templates
    └── workflows/                     # CI/CD automation
```

---

## How to Use This Repository

### 1. Follow Along Daily
Star and watch this repository to receive notifications when new days are published.

### 2. Deploy the Code
Each day includes deployable IaC. Prerequisites:
```bash
# Azure CLI
az login
az account set --subscription "<your-subscription-id>"

# Deploy with Bicep
az deployment group create \
  --resource-group <rg-name> \
  --template-file ./series/day-XXX-service/code/main.bicep \
  --parameters ./series/day-XXX-service/code/parameters.json
```

### 3. Contribute or Suggest Topics
See [CONTRIBUTING.md](./CONTRIBUTING.md) to request a service, report an issue, or submit improvements.

---

## Architecture Principles Applied Throughout

Every entry in this series is evaluated against these enterprise architecture principles:

| Principle | Application |
|-----------|-------------|
| **Security by default** | Private endpoints, RBAC, managed identities over keys |
| **Cost awareness** | SKU trade-offs, reserved capacity, tagging strategies |
| **Operational excellence** | Monitoring, alerting, and diagnostics enabled by default |
| **Reliability** | Availability zones, redundancy options, SLA tiers |
| **Governance** | Policy assignments, naming conventions, resource locks |

---

## Tech Stack

![Azure](https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white)
![Bicep](https://img.shields.io/badge/Bicep-IaC-informational)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?logo=githubactions&logoColor=white)

---

## License

This project is licensed under the [MIT License](./LICENSE). Use freely, attribute kindly.

---

*Published on [GitHub Pages](https://thinkleo987.github.io/azure-service-a-day) · Follow the series · Connect on LinkedIn*
