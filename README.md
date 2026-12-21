# Terragrunt Platform Architecture Lab

A production-style AWS infrastructure project built with Terragrunt and OpenTofu, covering multi-environment layout, isolated state, and account guardrails.

## What this project demonstrates

- Multi-environment infrastructure layout: `dev` and `prod`
- Separate state per deployable unit
- Centralized S3 backend configuration with native state locking
- Hierarchical configuration using `root.hcl`, `env.hcl`, and `region.hcl`
- Terragrunt dependency graphs and output passing
- AWS account guardrails through `allowed_account_ids`
- Cost-aware platform design, NAT Gateway disabled by default
- CI validation without requiring cloud credentials
- Architectural Decision Records and operational runbooks

## Target toolchain

- Terragrunt `1.2.4`
- OpenTofu `1.13.12`
- AWS provider `~> 6.0`

Set Terragrunt to execute OpenTofu:

```bash
export TG_TF_PATH=tofu
```

## Architecture

```mermaid
flowchart TD
  ROOT[root.hcl] --> DEV[dev]
  ROOT --> PROD[prod]

  DEV --> DNET[network]
  DNET --> DSG[security-group]
  DNET --> DEP[s3-endpoint]
  DNET --> DFL[flow-logs]

  PROD --> PNET[network]
  PNET --> PSG[security-group]
  PNET --> PEP[s3-endpoint]
  PNET --> PFL[flow-logs]
```

Each box under an environment is an independently managed Terragrunt unit with its own state key.

## Repository structure

```text
.
├── modules/
│   ├── network/
│   ├── flow-logs/
│   ├── security-group/
│   └── vpc-endpoints/
├── live/
│   ├── root.hcl
│   ├── dev/
│   │   ├── account.hcl
│   │   ├── env.hcl
│   │   └── us-east-1/
│   │       ├── region.hcl
│   │       ├── network/
│   │       ├── security-group/
│   │       ├── s3-endpoint/
│   │       └── flow-logs/
│   └── prod/
│       └── ...
├── docs/
├── scripts/
└── .github/workflows/
```

## Before your first AWS deployment

Replace the placeholder AWS account IDs in:

- `live/dev/account.hcl`
- `live/prod/account.hcl`

The account ID is deliberately used as an AWS provider guardrail. A deployment against the wrong account should fail rather than silently create infrastructure there.

The remote-state bucket name is derived from the AWS account ID:

```text
deyemzy-platform-state-<ACCOUNT_ID>
```

## Local validation

```bash
make check
```

This checks HCL formatting, OpenTofu formatting, and validates each Terraform/OpenTofu module without touching AWS.

## Deploy the DEV platform

Authenticate to the intended AWS account first, then verify:

```bash
aws sts get-caller-identity
```

Enter the DEV environment:

```bash
cd live/dev/us-east-1
```

Inspect discovered units:

```bash
terragrunt find
```

Inspect dependency order:

```bash
terragrunt dag graph
```

Bootstrap the state backend from the first unit:

```bash
cd network
terragrunt backend bootstrap
cd ..
```

Plan the complete DEV environment:

```bash
terragrunt run --all plan
```

Apply only after reviewing the plan:

```bash
terragrunt run --all apply
```

Expected order:

```text
network
├── security-group
├── s3-endpoint
└── flow-logs
```

The three downstream units can run after the network outputs exist.

## Cost posture

The default lab does not create a NAT Gateway. NAT Gateway is intentionally disabled because it creates recurring hourly and data-processing charges.

To enable it for a more production-like environment, change:

```hcl
enable_nat_gateway = true
```

in the relevant `env.hcl`.

Do not enable expensive platform components simply to prove that Terragrunt works.

## Platform roadmap

### Phase 1, Terragrunt fundamentals

- Network unit
- S3 gateway endpoint dependency
- Security group dependency
- Separate DEV and PROD state
- Environment inheritance
- DAG execution

### Phase 2, workload platform

- EKS cluster
- Managed node groups
- KMS envelope encryption
- IRSA / EKS Pod Identity
- ECR
- AWS Load Balancer Controller
- External Secrets

### Phase 3, enterprise controls

- GitHub Actions OIDC to AWS
- Environment-specific deployment roles
- Policy-as-code gates
- Drift detection
- Cost estimation
- PR plan artifacts
- Protected production approval

### Phase 4, multi-account platform

- AWS Organizations integration
- Shared-services account
- Security tooling account
- Centralized logging
- Transit Gateway
- Cross-account Route 53 and DNS patterns

## Further reading

See `docs/architecture.md` for the detailed design.
