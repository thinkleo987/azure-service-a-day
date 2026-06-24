# Day XXX — [Service Name]

> **Series:** 1 Azure Service a Day | **Category:** [Category] | **Difficulty:** [Beginner / Intermediate / Advanced]

---

## Service Overview

[2-3 sentences describing what this service is and what it does.]

### Why This Matters Architecturally

[1-2 sentences on why a Principal Consultant or Architect needs to understand this service well. What goes wrong without this knowledge?]

---

## Core Concepts

| Concept | Description |
|---------|-------------|
| **[Term 1]** | [Definition] |
| **[Term 2]** | [Definition] |
| **[Term 3]** | [Definition] |

---

## Architectural Patterns

### Pattern 1 — [Pattern Name]

[Describe the pattern and when to use it.]

```
[ASCII diagram or code block illustrating the pattern]
```

### Pattern 2 — [Pattern Name]

[Describe the pattern and when to use it.]

---

## Security & Governance Considerations

- **[Control 1]**: [Why and how]
- **[Control 2]**: [Why and how]
- **[Control 3]**: [Why and how]

---

## Design Decisions & Trade-offs

| Decision | Option A | Option B | Recommendation |
|----------|----------|----------|----------------|
| [Decision] | [Option A] | [Option B] | **[Choice]** — [brief reason] |
| [Decision] | [Option A] | [Option B] | **[Choice]** — [brief reason] |

---

## Deployment

```bash
az deployment group create \
  --resource-group <resource-group-name> \
  --template-file ./code/main.bicep \
  --parameters ./code/parameters.json
```

---

## Official Documentation

- [Service Overview](https://learn.microsoft.com/en-us/azure/...)
- [Security Baseline](https://learn.microsoft.com/en-us/security/benchmark/azure/baselines/...)
- [Pricing](https://azure.microsoft.com/en-us/pricing/details/...)

---

*← [Day XXX-1 — Previous Service](../day-XXX-1-previous/) | [Back to Index](../../README.md) | Next: [Day XXX+1 — Next Service](../day-XXX+1-next/) →*
