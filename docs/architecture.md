# Architecture

## Objective

Build a reusable AWS infrastructure platform where environments share implementation but retain independent state, configuration, and deployment boundaries.

## Design principles

### 1. Small state boundaries

The network, security group, VPC endpoint, and flow logs are separate Terragrunt units. This reduces the number of unrelated resources affected by any single state operation.

### 2. Configuration inheritance

`root.hcl` owns organization-wide concerns:

- remote state
- provider generation
- AWS account guardrails
- common tags

Environment and region files own values specific to their scope.

### 3. Explicit dependency contracts

The security-group and S3-endpoint units declare the network unit as a Terragrunt dependency and consume only its published outputs.

This creates a visible contract between platform components rather than relying on implicit resource discovery.

### 4. Cost-aware defaults

NAT Gateway is disabled by default. The project can demonstrate Terragrunt orchestration without incurring an always-on NAT charge.

### 5. Account safety

The generated AWS provider uses `allowed_account_ids`. A valid credential for the wrong AWS account is therefore not sufficient to deploy the platform.

## State model

One S3 bucket per AWS account:

```text
deyemzy-platform-state-<account-id>
```

One state object per Terragrunt unit:

```text
dev/us-east-1/network/tofu.tfstate
dev/us-east-1/security-group/tofu.tfstate
dev/us-east-1/s3-endpoint/tofu.tfstate
dev/us-east-1/flow-logs/tofu.tfstate
```

Production follows the same convention in its own account.

## Dependency graph

```mermaid
flowchart LR
  N[network] --> SG[security-group]
  N --> S3[S3 gateway endpoint]
  N --> FL[VPC flow logs]
```

`network` must be applied first. Once it completes, the three dependent units can be scheduled independently.

## VPC flow logs

Each environment records all VPC traffic (accepted and rejected) to its own S3 bucket, `platform-<env>-flow-logs-<account-id>`. The bucket is private, encrypted, HTTPS-only, and writable only by the AWS log delivery service for this account. Logs are written in hourly, Hive-style folders so they can be queried with Athena later.

| Setting | dev | prod |
|---|---|---|
| Retention | 30 days | 90 days |
| `force_destroy` | true | false |

Both settings live in `env.hcl`.

## Future target architecture

The next iteration should extend the graph as follows:

```mermaid
flowchart TD
  N[network] --> EKS[EKS]
  N --> RDS[RDS PostgreSQL]
  N --> EP[VPC Endpoints]
  EKS --> ADDONS[EKS Add-ons]
  ADDONS --> APP[Platform Workloads]
  KMS[KMS] --> EKS
  KMS --> RDS
```

The important design requirement is not the number of units. It is that state boundaries follow operational ownership and blast radius.
