## Faza 1 - Identity Security Foundation: From Uncontrolled Access to Approved Access

**Status:** Built, attacked 8 ways, holds. 8/8 tests passed.
**Date:** 11 November 2026
**Environment:** AWS Workload Account, Region eu-central-1

---

## The Problem We Solved

Every security team has the same nightmare: sensitive evidence sits in cloud storage, and anyone with the right role, link, or habit can open it. Policies say "ask for approval first." In practice, people skip it because it is slow, or because no one enforces it.

The result is not a technical failure. It is a trust failure. You cannot prove who saw what, when, and with whose permission.

AutoForge FAZA 1 fixes this with one enforceable rule:

> **No one reads evidence alone. Every read needs a second person, a recorded decision, and a short-lived access window.**

This is not a document. It is code. It runs on every request.

---

## What We Built - Architecture in Plain Language

Think of it like a bank vault with two keys:

1. **The Requester** knocks and says, "I need this file, for this reason, this exact version."
2. **The Approver** - a different person — checks and says, "Yes" or "No."
3. **The System** opens the vault for exactly 5 minutes, for that one version, for that one person. Then it closes.

### Components

| Component | What It Does | Why It Matters |
|-----------|--------------|----------------|
| **Amazon Cognito** | Proves who you are. Gives you a signed token. | No token, no entry. Identity is not guessed, it is verified. |
| **API Gateway (HTTP API)** | The front door. Checks your token before you reach the logic. | Stops anonymous calls before they touch any code. |
| **Lambda** | The judge. Checks Separation of Duties, status, expiry, ownership. | All security rules live here, in one place, not in the UI. |
| **Amazon DynamoDB** | The ledger. Stores every request, its status, who asked, who decided, when. | Audit trail is automatic. You cannot approve without leaving a record. |
| **Amazon S3 + KMS** | The vault. Files are encrypted at rest with customer-managed keys. | Even if someone gets the disk, they get ciphertext, not files. |
| **S3 Object Lock** | The seal. Prevents deletion or overwrite for a retention period. | Evidence cannot be quietly deleted or replaced after the fact. |
| **【entity-AWS CloudTrail¦canonical_name=AWS】 + EventBridge + 【entity-SNS¦canonical_name=SNS】** | The alarm. Logs everything, alerts on sensitive actions. | If something unusual happens, someone knows immediately. |
| **Service Control Policies (SCPs)** | The constitution. Blocks dangerous actions at the organization level, e.g. deleting KMS keys. | Even an admin cannot accidentally disable core protections. |

---

## Security Properties - What Was Tested

- **Separation of Duties:** Requester and Approver must be different people. Enforced by comparing Cognito `sub` claims in Lambda.
- **No Self-Approval:** You cannot approve your own request, even if you call the API directly.
- **Atomic Approval:** DynamoDB `ConditionExpression` prevents double-approval race conditions.
- **Version Binding:** Every approval binds to a specific `object_version_id`. If the file changes later, the approval does not follow the new version.
- **Short-Lived Access:** Presigned URLs live for 5 minutes. A leaked URL is almost useless.
- **Expiry Enforcement:** Requests expire. Expired IDs cannot be reused, even if saved or shared.
- **Ownership Enforcement:** Knowing a request ID is not enough. You must be the creator to use it.
- **Fail-Closed:** Any error, missing field, invalid token, or unexpected state results in denial, not access.
- **Least Privilege:** Roles have only the permissions they need.
- **KMS Deletion Protection:** SCP blocks KMS key deletion at the organization root. This protection stays on.

---

## What We Built, Day by Day

### Day 6 - IAM Roles & Least Privilege

We created five roles with Terraform. No extra complexity, no "everyone can do everything."

- **Requester:** Can create requests. Cannot delete protected evidence. Cannot change KMS key policy. Cannot tamper with security logs.
- **Approver:** Can review, approve, reject. Cannot approve their own request.
- **EvidenceLambdaRole:** Runs evidence operations. Only the S3 and KMS permissions it needs. Nothing more.
- **SecurityAuditor:** Can read security findings and evidence metadata. Cannot change protected data.
- **BreakGlass:** Emergency access only. Requires MFA. Every use is audited.

We proved least privilege with real denials, not with a policy document:

- Requester tries `s3:DeleteObject` → **AccessDenied**
- Requester tries `kms:PutKeyPolicy` → **AccessDenied**
- Requester tries unauthorized log operation → **AccessDenied**

Code: `modules/access-control/roles.tf`, `policies.tf`, `trust-policies.tf`
Evidence: `evidence/FAZA-1/DAY-6-IAM-ROLES`

### Day 7 - Permission Boundary

A Permission Boundary is a ceiling. Even if someone attaches a permissive policy to a role, the role can never go above the boundary.

- Boundary policy created and applied to roles.
- `iam:PermissionsBoundary` condition used to control who can create roles.
- Role creation is limited - you cannot create a role without a boundary.

Tests:

- Create role without boundary → **DENY**
- Use permission outside boundary → **DENY**
- Try to attach `AdministratorAccess` → **DENY, outside boundary**

Code: `modules/access-control/boundary.tf`
Evidence: `evidence/FAZA-1/DAY-7-Permission-Boundary`

This is why a compromised admin cannot escalate to full admin by creating a new super-role. The boundary stops it.

### Day 8 - Access Analyzer + BreakGlass

- **IAM Access Analyzer** enabled. Account and Organization findings reviewed.
- **BreakGlass role** created. Trust policy requires MFA. No MFA, no assume.
- **EventBridge → SNS → Email** alert wired. When BreakGlass is used, an email goes out immediately.
- **MFA AssumeRole tested.** CloudTrail checked for BreakGlass event. Email alert tested.

BreakGlass documentation answers four questions every auditor asks:

1. **When is it used?** Only for emergencies when normal access is broken.
2. **Who authorizes it?** A human approver, not self-authorized.
3. **How is it logged?** CloudTrail + EventBridge + SNS. Every use leaves a trail.
4. **What is checked after?** What was done, why, and whether access was revoked.

Doc: `docs/break-glass.md`
Evidence: `evidence/FAZA-1/DAY-8-Access-Analyzer-BreakGlass`

BreakGlass is not a backdoor. It is a glass box — you can break it, but everyone hears it.

### Day 9 - Protected S3 + KMS

Evidence and security files live in protected storage, not in a normal bucket.

- **Customer-managed KMS key** created. Key policy restricted.
- **Protected S3 bucket** created. **Block Public Access ON.** **SSE-KMS encryption ON.** **Versioning ON.** **SecureTransport enforced** — HTTP is denied, only HTTPS works.
- Synthetic test file uploaded.

Tests:

- Public access → **DENY**
- HTTP access → **DENY**
- Unauthorized `DeleteObject` → **DENY**
- Unauthorized KMS operation → **DENY**
- Identity without KMS permission tries to read file → **DENY**
- Authorized upload → **SUCCESS**
- Authorized read → **SUCCESS**
- S3/KMS operations verified in CloudTrail.

Code: `modules/forensics-vault/s3.tf`, `kms.tf`, `policies.tf`
Evidence: `evidence/FAZA-1/DAY-9-Forensics-Vault`

No extra Secrets Manager rotation or secret policies in this phase — no real secrets are used, so we did not build complexity we do not need.

### Day 10 - S3 Object Lock

Evidence must survive even if someone tries to delete it during retention.

- Separate test bucket created. Object Lock enabled **at bucket creation** — you cannot add it later.
- Versioning verified.
- **GOVERNANCE mode** tested — protected, but an authorized user can override with special permission.
- **COMPLIANCE mode** tested — protected, no one can override, not even the root. That is why we used a separate test bucket and minimum retention. COMPLIANCE cannot be undone.
- Synthetic file uploaded. Delete during retention tested.

Result: Protected version **cannot be deleted** during retention.

Doc: `docs/object-lock-test.md`
Evidence: `evidence/FAZA-1/DAY-10-S3-Object-Lock`

Object Lock is the seal. It proves the evidence you approved is the evidence that still exists.

### Day 11 - Approval Gate Infrastructure

The mechanism that makes Requester and Approver work together safely.

- **DynamoDB table** created. Fields: `request_id`, `requester`, `status`, `created_at`, `expires_at`, `approver`, `decision_time`.
- **Amazon Cognito:** Requester test user + Approver test user. Authentication on. Token validation on.
- **API Gateway endpoints:**
    - `POST /request`
    - `POST /approve/{id}`
    - `POST /reject/{id}`
    - `GET /access/{id}`

Test: Call API without authentication → **HTTP 401**.

Evidence: `evidence/FAZA-1/DAY-11-Approval-Gate-Infrastructure`

### Day 12 - Approval Gate Logic

Lambda enforces the rules. Four functions, one rule each.

**create_request:**
- Creates unique request ID.
- Identifies requester from token.
- Status = `PENDING`.
- Writes created + expiry timestamps.
- Saves to DynamoDB.

**approve_request:**
- Only `PENDING` requests accepted.
- Requester and Approver must be different.
- Uses DynamoDB `ConditionExpression` for atomic update.
- Status → `APPROVED`. Saves approver identity + decision timestamp.

**reject_request:**
- Only `PENDING` accepted.
- Status → `REJECTED`. Saves approver + timestamp.

**get_access:**
- Request must exist. Status must be `APPROVED`. Expiry must not have passed.
- Only then returns presigned URL, **5 minutes**.

Every operation logs: Request ID, Actor, Action, Timestamp, Result.

Code: `application/approval-gate/create_request.py`, `approve_request.py`, `reject_request.py`, `get_access.py`
Evidence: `evidence/FAZA-1/DAY-12-Approval-Gate-Logic`

### Day 13 - Approval Gate Security Tests

We attacked the system 8 ways.

**Result: 8/8 PASS.**

| Attack | What we tried | What happened |
|--------|---------------|---------------|
| Self-approval | Requester approves own request | Blocked - 403 |
| No token | Approve with no identity | Blocked - 401 |
| Double-approve | Approve same request twice | Second blocked - 409 |
| Expired | Use old request ID | Blocked - 403 |
| Unapproved | Download before anyone said yes | Blocked - 403 |
| Approved | Proper flow: ask, approve, download | **Worked - 200, file verified** |
| Rejected | Download after a "no" | Blocked - 403 |
| Stranger | Use someone else's request ID | Blocked - 403 |

Full evidence: `evidence/phase-1/day-13/test-results.md` + `test-cases.json`
Evidence: `evidence/FAZA-1/DAY-13-Security-Tests`

We do not hide testing mistakes. Three false passes were caught — wrong Cognito pool, missing VersionId, wrong field name — and re-run until every pass was real.

---

## Live Demo

```bash
# 1. Requester asks
POST /request
{ "object_key": "tenants/<TENANT>/evidence/<FILE>",
  "reason": "audit review",
  "object_version_id": "<VERSION_ID>" }
→ REQ-<EXAMPLE>, PENDING

# 2. Approver says yes - a different person
POST /approve/REQ-<EXAMPLE>
{ "decision_reason": "approved for audit" }
→ APPROVED

# 3. Requester downloads - 5 minutes only
GET /access/REQ-<EXAMPLE>
→ 200 + presigned URL (300s)
→ File: {"workload-final": true}