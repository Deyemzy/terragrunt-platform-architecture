# Operator Runbook

## Pre-flight checks

```bash
terragrunt --version
tofu version
aws sts get-caller-identity
```

Confirm the AWS account ID matches the environment's `account.hcl`.

## Plan one unit

```bash
cd live/dev/us-east-1/network
terragrunt plan
```

## Plan one environment

```bash
cd live/dev/us-east-1
terragrunt run --all plan
```

## Apply one environment

```bash
terragrunt run --all apply
```

## Inspect dependency graph

```bash
terragrunt dag graph
```

## Destroy policy

Do not run `terragrunt run --all destroy` against production as an ad-hoc operator command.

For production, destructive operations should require:

1. explicit change record
2. reviewed plan
3. protected deployment environment
4. confirmed backup/recovery posture
5. peer approval

## Recovery principle

Do not edit remote state manually as a first response. Determine whether the problem is configuration drift, provider state, import requirements, or a genuinely corrupt state before taking state surgery actions.
