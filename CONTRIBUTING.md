# Contributing to 1 Azure Service a Day

Thank you for your interest in contributing! This series benefits from the broader Azure community sharing knowledge, spotting errors, and suggesting improvements.

---

## Ways to Contribute

### 1. Report an Error or Outdated Content
Azure services evolve quickly. If you spot outdated pricing, deprecated features, or incorrect code:

1. Open an [Issue](../../issues/new?template=content-correction.md)
2. Include: the day number, the specific error, and the correct information with a reference link

### 2. Suggest a Service or Topic
Have a service you'd like to see covered?

1. Open an [Issue](../../issues/new?template=service-request.md)
2. Include: the service name, why it's useful, and the intended audience level

### 3. Improve Existing Content
- Fix typos, grammar, or clarity
- Add architecture diagrams
- Improve Bicep/Terraform code
- Add Terraform equivalents where only Bicep exists

### 4. Submit a New Day Entry
See the [Template](./templates/day-template/) for the expected structure. Each day entry must include:
- `README.md` — full service deep-dive following the template
- `code/main.bicep` — deployable Bicep template
- `code/parameters.json` — parameter file

---

## Content Standards

Each entry must meet these quality bars:

- **Architectural perspective**: Goes beyond "what is this service" to "how should architects make decisions about it"
- **Security first**: Covers at minimum: network exposure, identity/access, encryption at rest, and audit logging
- **Deployable code**: Bicep must be syntactically valid and follow naming conventions
- **Links to official docs**: Every entry links to the Microsoft Learn official documentation
- **Beginner accessible, expert useful**: A newcomer can understand the overview; an expert finds the design trade-offs valuable

---

## Pull Request Process

1. Fork the repository
2. Create a branch: `day-XXX-service-name` or `fix/day-XXX-description`
3. Follow the template structure
4. Submit a PR with a clear description of what was added or changed
5. One of the maintainers will review within 5 business days

---

## Code Style for Bicep

- Use `camelCase` for parameter and variable names
- Include `@description()` decorators on all parameters
- Always include `@allowed()` on enum parameters
- Use `tags` parameter and apply consistently
- Include `output` declarations for resource IDs and names
- Comment non-obvious design choices

---

## Naming Conventions Used in This Repository

All examples follow CAF naming conventions:

```
Resource Groups:   rg-<workload>-<env>-<region>-<instance>
Virtual Networks:  vnet-<workload>-<env>-<region>-<instance>
Storage Accounts:  st<workload><env><uniquesuffix>
Key Vaults:        kv-<workload>-<env>-<uniquesuffix>
App Services:      app-<workload>-<env>-<region>-<instance>
```

Reference: [Azure Naming Conventions — CAF](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)

---

## Code of Conduct

Be respectful, constructive, and inclusive. This is a learning community.
