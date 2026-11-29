<div align="center">

# AutoForge

### Automotive Supplier Financial Transaction Recovery Assurance

**From Production Dependency to Digital Resilience.**

AutoForge cuts an AWS workload off from its DynamoDB ledger on purpose, recovers it in Azure from the last validated checkpoint, replays only what was lost, and seals the result in signed evidence that can be verified offline.

</div>

<div align="center">

![AWS](https://img.shields.io/badge/AWS-Cloud%20Infrastructure-FF9900?style=for-the-badge&logo=amazonwebservices&logoColor=white)
![Azure](https://img.shields.io/badge/Azure-Recovery%20Environment-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Python](https://img.shields.io/badge/Python-Workload%20%26%20Verification-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containerized%20Workload-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![KMS](https://img.shields.io/badge/KMS-Signed_Evidence-FF9900?style=flat-square)

<div align="center">

![AutoForge Security Architecture](visuals/security-architecture.png)

*AWS fails on purpose. Azure proves it survived. Evidence proves we didn't lie.*

</div>

---

## How Security Is Enforced

*A successful test must not bypass security controls. A successful result is not sufficient unless its evidence can be independently verified.*

**1. Four-Eyes Approval**

Requester and Approver are separate identities. Self-approval is rejected. Requests remain `PENDING` until an authorized approval decision. Approved access is scoped and limited to five minutes.

**2. Security Precondition Gate**

*Before a controlled failure test executes, three security boundaries must pass:*

- IAM isolation
- Evidence storage protection
- Requester / Approver separation

A failed or incomplete check blocks execution. The gate result is retained as part of the evidence record.

**3. Evidence Integrity**

*JSON artifacts are canonicalized using RFC 8785, hashed with SHA-256, and signed using AWS KMS asymmetric ECDSA P-256. Evidence is stored in S3 with Object Lock protection.*

**4. Independent Offline Verification**

A separate verifier checks the evidence package against a pinned trusted public key. It uses no AWS or Azure SDKs and requires no cloud account access.
Tampered evidence returns `INVALID`. Missing mandatory evidence returns `INCOMPLETE`.
A valid signature confirms the integrity of the signed content and its verification against the trusted public key. It does not establish that the original source data was truthful.

## From Werk to Cloud: I Went To Find The Problem.

I went to BMW Group Plant Leipzig on purpose, not to work on the line, but to see it through a security and resilience lens: where does a system break when one dependency disappears?

I saw it when a whole line went quiet because one part didn't arrive, with everything else ready and still nothing moving, and it was never about a broken machine, it was about dependence.

That is exactly how the cloud fails. Perfect code, healthy infrastructure, green deployment and the business stops the moment one critical service disappears. In Leipzig it was a physical part. In AutoForge it is access to an *AWS* DynamoDB ledger.

So I built AutoForge to prove it, not to claim it. I built a test supplier payment system in *AWS*, blocked its DynamoDB access, restored the last checkpoint in *Azure*, replayed only the missing payments, checked for missing or duplicate payments, and sealed the result in a signed evidence file that can be verified offline.

Because neither a plan nor a deployment proves anything - only a tested, measured and independently verifiable recovery does.

*AutoForge is an independent personal project born from what I witnessed at BMW Group Plant Leipzig. It is not affiliated with, commissioned by, or endorsed by BMW Group.*
---

## From Assumption to Proof

| What We Assume | What AutoForge Tests and Verifies |
|---|---|
| A recovery plan exists, so recovery will work. | Measures actual recovery time, checkpoint lag, transaction recovery gap, and results against a predefined recovery objective. |
| A successful deployment means the business operation survived. | Reconciles the independent expected transaction set against the recovered Azure ledger, identifying missing transactions, replay attempts, duplicate business outcomes, and inconsistent transaction states. |
| Azure is ready to serve as a recovery environment. | Tests checkpoint restoration and transaction replay in Azure Container Apps using the same recorded Docker image digest as the AWS workload. |
| Evidence is trustworthy because our system generated it. | Uses SHA-256 hashes and AWS KMS signatures, then verifies the package offline against a separately pinned trusted public key. |
| A running container means recovery is complete. | Counts recovery only after the first successful, business-validated supplier financial transaction in Azure. |
| One person can approve critical actions. | Enforces separate Requester and Approver identities and requires an authorized approval before the controlled failure test. |

**The distinction matters:** operational recovery and evidence integrity are evaluated separately. A valid signature protects the integrity of signed content; it does not establish that the original source data was truthful.

---

## Security Foundation

I did not start with a demo. I started with the security foundation. AWS accounts are separated to reduce cross-account blast radius. Targeted SCP guardrails protect critical organizational and security configurations. IAM roles follow least-privilege principles and use permission boundaries where required. Protected evidence storage uses S3, KMS, and Object Lock controls. Evidence access is governed by the Four-Eyes Approval Gate, with separate Requester and Approver identities, rejection of self-approval, and a five-minute access window. Break-glass access requires MFA and triggers an EventBridge-to-SNS alert. CloudTrail records relevant API activity, while AWS Config tracks supported resource configuration states and changes.

---

## What AutoForge Is Designed to Verify

**Automotive Supplier Financial Workflow** - A Python application implements a business-realistic supplier finance process covering invoice submission, invoice validation, approval, payment instruction creation, payment processing, and settlement recording. The workflow follows defined financial transaction rules and uses controlled test records. No real money is transferred.
**Independent Test Harness** - Maintains the expected transaction set independently from the AWS workload. It provides the reference data needed to evaluate recovery and reconciliation.
**AWS Primary Workload** - A Dockerized Python Financial Transaction Processor runs on EC2 and records supplier invoice and payment transaction states in an AWS DynamoDB ledger. Unique transaction IDs, idempotency keys, financial record references, and explicit state transitions are used to track processing and prevent duplicate business outcomes.
**Controlled Dependency Failure** - After approval and security precondition checks, a separately privileged operator applies a pre-created test-only restriction to the processor's DynamoDB access. CloudTrail records the relevant administrative activity. The failure is limited to the intended workload identity.
**Azure Recovery Environment** - Azure Container Apps runs the same recorded Docker image digest as the AWS workload. Entra Managed Identity authorizes access to the recovery resources. Azure Blob Storage holds the validated checkpoint.
**Checkpoint Restoration & Replay** - The system restores the last validated checkpoint and replays transactions after its recorded watermark from the independent Test Harness.
**Business-Level Reconciliation** - The recovered transaction set is compared with the expected transaction set. Missing transactions, replay attempts, duplicate business outcomes, ordering errors, and invalid state transitions are identified separately.
**Measured Recovery** - RTO, RPO outcome, checkpoint lag, and recovery gap are calculated against predefined scenario objectives. RTO ends only after the first successful, business-validated supplier financial transaction is processed and recorded in Azure.
**Regulatory Evidence Mapping** - A versioned Regulatory Mapping Matrix connects selected ISO/IEC 27001, TISAX / VDA ISA, NIS2, GDPR, and CRA requirements to relevant implemented controls, executed tests, and evidence. Legal and organizational requirements remain outside the technical assessment.
**Independent Transaction Test Harness** - Maintains an independent reference record of expected supplier invoices, payment instructions, transaction states, and settlement outcomes. It is isolated from the AWS transaction processor and provides the reference data used to verify recovery and reconciliation.

---

## Business Flow

AutoForge delivers a business-realistic financial workflow designed for automotive suppliers, going beyond a generic order-processing demonstration.

The workflow covers the end-to-end supplier finance lifecycle:

Supplier invoice submission and validation
Invoice reference and amount consistency checks
Duplicate invoice detection
Invoice approval and rejection
Payment instruction creation
Payment processing state transitions
Simulated settlement recording
Transaction idempotency and duplicate outcome prevention
Financial record reconciliation following cloud dependency failure
The application operates on controlled test records governed by realistic supplier finance business rules. It does not integrate with real supplier ERP systems, banking networks, payment gateways, or production financial systems. No real funds are transferred, and no confidential third-party financial data is processed.

Its purpose is to verify the integrity, consistency, and recoverability of the financial transaction workflow, rather than to operate a live payment service.

## Controlled Validation

I distinguish completed Faza 1 security tests from Faza 2 recovery tests that are still being implemented. I only claim results that have actually been tested.

**IAM Boundaries** - I attempted to delete a protected S3 object as Requester. Access was denied. I attempted to modify the KMS key policy. Access was denied. Permission boundaries enforced the intended restrictions.
**Four-Eyes Approval** - I tested self-approval and unauthorised access; both were rejected. A separate Approver identity approved the request, granting temporary access for five minutes. Expiration was tested.
**Evidence Storage** - I attempted to delete a protected Object Lock object. The operation was denied.
**Break-Glass** - Emergency access requires MFA. Its use triggers an EventBridge-to-SNS alert. This control is configured, not merely planned.
**Access Control** - An unauthenticated API request was rejected.

---

## AWS Foundation

Governance before infrastructure. The AWS organization was designed to restrict high-impact misconfigurations and reduce cross-account blast radius.

- 4 AWS accounts: Management, Log Archive, Security, and Workload.
- Root MFA enabled.
- Targeted SCP guardrails protect critical organizational and security configurations.
- No broad `Deny *` policy.
- Terraform foundation with modular infrastructure, versioned and encrypted S3 remote state, and state locking.
- Default project and environment tags.
- $20 monthly AWS budget with alerts at 50%, 80%, and 100%.

[Full Faza 0 details →](docs/FAZA-0-Org-S3-Backend-Budgets-Tagging.md)

---

## IAM, Approval & Evidence Protection

Protected evidence access is governed by a recorded Four-Eyes Approval Gate. Requester and Approver are separate identities, self-approval is blocked, and approved access is limited to five minutes.

- 5 IAM roles with least privilege and permission boundaries.
- Four-Eyes Approval Gate: Requester ≠ Approver, no self-approval.
- Protected S3 and KMS resources.
- S3 Object Lock tested in GOVERNANCE and short-duration COMPLIANCE test configurations.
- Break-glass access requires MFA and triggers EventBridge → SNS alerts.
- 8/8 Approval Gate security tests passed.

[Full Faza 1 details →](docs/FAZA-1-Identity-Security-Approved-Access-Gate.md)

---

## Faza 1 Live Demo - Four-Eyes Approval & Security Testing

*Try To Break It - This Is What Happens*

### Requester - Requesting Is Not Access

```http
POST /request
Content-Type: application/json
```

```json
{
  "object_key": "tenants/<TENANT>/evidence/<FILE>",
  "reason": "audit review",
  "object_version_id": "<VERSION_ID>"
}
```

**Response:**
```text
REQ-<EXAMPLE>
status: PENDING
```

**What happens:** The system creates a pending request. No download URL is issued and no file is returned.

*Requesting access does not grant access.*

### Approver - A Separate Identity Must Approve

```http
POST /approve/REQ-<EXAMPLE>
Content-Type: application/json
```

```json
{
  "decision_reason": "approved for audit"
}
```

**Response:**
```text
status: APPROVED
```

**What happens:** The system checks that the approver is not the requester and that the request is still `PENDING`. Self-approval and invalid state transitions are rejected.

*The requester cannot approve their own request.*

### Requester - Temporary, Version-Specific Access

```http
GET /access/REQ-<EXAMPLE>
```

**Response:**
```text
200 OK
presigned_url: <TEMPORARY_URL>
expires_in: 300 seconds
```

**What happens:** The system verifies approval status, request expiry and requester identity before issuing a five-minute pre-signed URL for the requested object version.

*Access is temporary, identity-checked and tied to the requested evidence version.*

### Negative Tests - What Gets Blocked

| Test | Expected result |
|---|---|
| Requester approves own request | `403 Forbidden` |
| Unauthenticated API request | `401 Unauthorized` |
| Approve the same request twice | `409 Conflict` |
| Access an expired request | `403 Forbidden` |
| Download before approval | `403 Forbidden` |
| Access another user's request | `403 Forbidden` |

**The security principle:** Approval is not a formality. It is an enforced access-control decision, tested against both permitted and rejected operations.

---

## FAZA 2 - In Build

### AWS Fails On Purpose. Azure Proves It Survived.

This is where the system is put to the test. The foundation is already trusted. The approval model is already proven — no one can act alone, and no evidence can be changed silently. Now that same system is subjected to a controlled, approved, and audited dependency failure.

**Status:** `Faza 0 - Verified` | `Faza 1 - Verified, 8/8 Security Tests Passed` | `Faza 2 - In Build`

### How One Test Run Works

Every test run follows a single enforced sequence. It begins with approval, because no failure is injected without authorization. The request goes through the Faza 1 Approval Gate, where requester and approver must be separate identities. Without approval, nothing happens.

Once approved, access to DynamoDB is revoked for the Order Processor through a pre-created, test-only deny policy. This is executed by a separately privileged operator and recorded in CloudTrail. It is not a feature flag and it is not a simulated error. It is a real, observable revocation of cloud access.

From there, *Azure* takes over. *Azure* resumes the workload from the last validated checkpoint, using the same immutable Docker image digest as *AWS*. There is no rebuild, no shortcut, and no different code path. The business continues on the exact same software, in a different cloud.

What follows is what most systems never do. The expected transactions from the independent test harness are reconciled against the final *AWS* and *Azure* ledgers, with lost, re-executed, and duplicate business outcomes counted separately, because they are not the same failure. Recovery is then measured, not assumed. RTO ends only at the first successful, business-validated transaction in *Azure*. A running container is not recovery. A healthy endpoint is not recovery. A completed business transaction is recovery.

The result is then sealed. The evidence package is canonicalized with RFC 8785, hashed with SHA-256, and signed with *AWS* KMS ECDSA P-256, before being stored under S3 Object Lock. Finally, a separate, SDK-free verifier checks that package offline against a pinned trusted public key, with no *AWS* access, no *Azure* access, and no trust in the system that produced it. Tampered evidence returns INVALID. Missing mandatory evidence returns INCOMPLETE. A valid signature confirms integrity, not that the source data was truthful.

Operational success and evidence integrity are evaluated separately throughout. A test can fail operationally and still produce valid evidence. A test can succeed operationally and still produce invalid evidence. AutoForge reports both, independently.

### The Azure Baseline

Azure is not treated as a demo environment. It is built to the same security standard as Faza 1, with identity, network, and validation designed as one system.

Identity is built on Entra ID RBAC, PIM, and Managed Identity, with no long-lived secrets and no standing privileged access. The Four-Eyes control model from Faza 1 is carried into Azure, not reinvented. The network is segmented with VNet and NSG enforcement, with Private Endpoint for Blob Storage and Key Vault for secrets and keys, so checkpoints remain isolated, protected, and access-controlled before recovery is ever attempted. Validation is enforced through Terraform and Checkov, with GitHub Actions and OIDC keyless deployment, under a fail-closed rule: a policy violation blocks deployment, and uncertainty is never reported as success. A missing artifact becomes INCOMPLETE. An API error becomes UNVERIFIABLE. It never becomes a PASS.

### From Technical Proof To Regulatory Evidence

Faza 1 proved what happened. Faza 2 proves what it means for assessment.

A single versioned matrix governs this mapping, connecting each framework requirement to a technical control, a test, an evidence artifact, a result, and a limitation. The scope covers ISO/IEC 27001, TISAX / VDA ISA, NIS2, GDPR, and the Cyber Resilience Act. Where evidence is missing, the matrix records it as missing. Where applicability requires legal assessment, it records it as NEEDS_ASSESSMENT.

The boundary is stated clearly. AutoForge produces technical evidence that supports assessment and assurance. It does not issue certifications, it does not issue TISAX labels, and it does not guarantee audit outcomes. What it gives an auditor is something most systems cannot: a signed, independently verifiable record of what was tested, what passed, what failed, and what remains untested.

---

## Why This Exists

Most engineering teams say they deployed to Azure. That is not resilience. That is deployment.

AutoForge exists for a different standard: prove the business survived, prove every transaction, and prove the evidence itself. It is built for organizations where one cloud dependency cannot be allowed to stop the business - Automotive, Finance, Insurance, and Energy.

If the dependency fails, the question is not whether you have a plan. The question is whether you can prove it worked.















































































Almaniyada hansı real biznes problemi şirkətlərə ən çox pul itirdir və həlli üçün büdcə ayırmağa məcbur edir?



Hansı problemi həll edən mütəxəssis 5–10 il sonra da yüksək dəyərli olacaq və asanlıqla əvəz edilməyəcək?



AutoForge-u həmin problemə necə bağlayaq ki, layihə sadəcə GitHub demosu yox, real mühəndislik və kommersiya qabiliyyətinin sübutu olsun?