# ADR-001: S3 Remote State with Native Locking

## Status

Accepted.

## Context

Local state is unsuitable for collaborative infrastructure management. The platform requires durable remote state and protection against simultaneous writers.

## Decision

Use the S3 backend with one bucket per AWS account and unique object keys derived from Terragrunt's relative unit path. Enable native lockfiles with `use_lockfile = true`.

## Consequences

- State is centrally stored and encrypted at rest by S3 backend configuration.
- Each Terragrunt unit retains an independent state object.
- Concurrent writers are protected by backend locking.
- Backend bootstrap becomes a deliberate platform setup step.
