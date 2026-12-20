# ADR-002: Environment-per-Account Layout

## Status

Accepted for the target architecture.

## Context

A Lead Platform Architect project should demonstrate isolation beyond naming conventions. Separate AWS accounts provide stronger administrative, billing, quota, and security boundaries than placing all environments in one account.

## Decision

Model DEV and PROD as separate AWS accounts, even if the initial lab is temporarily tested in only one sandbox account.

Each account has its own `account.hcl`, state bucket, and AWS account guardrail.

## Consequences

- Production has a smaller administrative blast radius.
- Cross-account access must be intentionally designed.
- CI/CD will eventually assume a different deployment role for each environment.
- State cannot be accidentally shared between DEV and PROD.
