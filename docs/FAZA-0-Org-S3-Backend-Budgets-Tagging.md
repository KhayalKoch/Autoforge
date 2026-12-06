# FAZA 0 - Foundation: Governance Before Infrastructure

**Status:** Verified via CLI. Plan reviewed, not applied.
**Date:** 2 October 2026
**Environment:** AWS Management Account, Region eu-central-1

---

## The Principle

Most portfolios deploy a service, then secure it afterward.
I did the opposite: before a single bucket, key, or detection service went live, the Organization itself was already designed to restrict the mistakes that cause real breaches.

> **Governance before infrastructure. No resource is created before the organization is designed to restrict high-impact misconfigurations.**

---

## What Was Built

**Result: 4 accounts, targeted SCP guardrails, Terraform foundation with locked state, and 3 budgets ($1 / $5 / $20) - fully verified via CLI, no assumptions.**

### AWS Organizations

AWS Organizations created. All Features enabled.

- **Management account** - organization control only. Not for daily workload.
- **Log Archive account** - central CloudTrail logs, security logs, evidence storage.
- **Security account** - security services, approval workflow, detection.
- **Workload account** - test resources, synthetic data, security tests.

4 accounts, isolated with reduced cross-account blast radius. If Workload is compromised, Log Archive is designed to preserve centralized evidence.

### Root Account Security

- Root MFA enabled.
- Root is not used for daily operations.
- Management account is not used for daily workload.
- Access is IAM-based.

Root can auth, but does nothing day-to-day. This is not paranoia — it is blast radius control.

---

## Service Control Policies - Targeted, Not Broad

Workload account has SCP guardrails. Management account does **not** get workload SCPs — you do not block the account that manages the organization.

What is blocked:

- Leaving the Organization - member accounts cannot leave.
- Disabling CloudTrail - logs cannot be turned off.
- Disabling AWS configuration history cannot be erased.
- Disabling GuardDuty - detection cannot be silenced.
- Scheduling KMS key deletion - keys cannot be deleted to ransom data.

What is **not** done:

- No broad `Deny *` policy. We do not block everything and then carve exceptions. We block specific dangerous actions and prove each one.
- No workload SCP on Management. Management must stay able to manage.
- SCP behaviors tested via CLI - each denial verified, not assumed.

**Design principle:** deny by default for dangerous actions, prove the exception.

---

## Terraform Foundation

- Terraform repository created.
- Modules structure created.
- Environments structure created.
- S3 remote state created.
    - Versioning ON.
    - Encryption ON.
    - Block Public Access ON.
- State locking via S3 native lockfile.
- Resource tagging applied:
    - `Project = AutoForge`
    - `Environment = Dev`
    - `ManagedBy = Terraform`

State is versioned, encrypted, locked, and private.

### Tooling

- **Terraform:** `v1.9.5`
- **Platform:** `windows_amd64`
- **Backend:** S3, key `global/terraform.tfstate`, Region `eu-central-1`
- **Branch:** `main`, up to date with `origin/main`

### Formatting & Validation

- `terraform validate` reported successful validation with provider-related warnings.
- `terraform fmt -check` follow-up recorded: the local `diff` executable was not found in `PATH`, so no diff could be generated. This is not proof of a formatting failure.
- Provider warning for `aws.workload` declaration requires confirmation against child module requirements.
- No Terraform source changes were applied as part of this check.

### Terraform Plan - Reviewed, Not Applied

Plan completed successfully:

- **1 to add:** Break-glass email subscription
- **2 to change:** `workload_role`, `prototype_key`
- **0 to destroy**

The plan was reviewed but **not applied**. The reason and expected impact of the two changes must be documented before a future apply. No Faza-0 changes were applied during this audit.

---

## AWS Cost Control

Three budgets, three tripwires. Not one budget that you notice too late.

- **Budget 1: $1** - the canary. An early cost-warning threshold. Even a tiny forgotten resource triggers it. You do not wait until month-end to notice.
- **Budget 2: $5** - the warning. Something is running that should not be.
- **Budget 3: $20** - upper alert threshold. With 50% / 80% / 100% alerts inside it.
    - 50% ($10) - early warning, investigate.
    - 80% ($16) - investigate now.
    - 100% ($20) - stop and review.

Cost control is security control. An attacker who spins up resources burns money first. The $1 budget is an early alarm.

Verified status at audit time:
- **Actual cost:** USD 0.052
- **Forecast cost:** USD 1.312
- **Reported status:** HEALTHY

Budgets provide cost monitoring and alerts; they do not automatically stop resources.

---

## Repository Security

- `.gitignore` present.
- Terraform state files excluded by ignore rules.
- Variable / environment files excluded by ignore rules.
- Private key patterns excluded by ignore rules.
- `.gitignore` alone does not prove secrets were never committed. Tracked-file / history review must be recorded separately.

**Working-tree hygiene:**
- `terraform/planoutput.txt` is untracked and must not be committed or published before a sensitivity review.
- `terraform/.terraform.lock.hcl` is untracked; review and decide whether it should be version-controlled.

---

## Verification

```bash
# Organizations
aws organizations list-accounts
# → 4 accounts, ACTIVE

# SCPs
aws organizations list-policies --filter SERVICE_CONTROL_POLICY
# → Targeted SCPs, no broad Deny *

# SCPs on Workload
aws organizations list-policies-for-target --target-id <WORKLOAD_ID> --filter SERVICE_CONTROL_POLICY

# Budgets
aws budgets describe-budgets --account-id <ACCOUNT_ID>
# → 3 budgets: $1, $5, $20 — all HEALTHY
# → $20 budget has 50% / 80% / 100% alerts

# Terraform state
aws s3api get-bucket-versioning --bucket <TF_STATE_BUCKET>
aws s3api get-bucket-encryption --bucket <TF_STATE_BUCKET>
aws s3api get-public-access-block --bucket <TF_STATE_BUCKET>