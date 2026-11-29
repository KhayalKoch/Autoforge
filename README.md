<div align="center">

# AutoForge

### Automotive Supplier Financial Transaction Recovery Assurance

**From Production Dependency to Digital Resilience.**

AutoForge cuts an *AWS* workload off from its DynamoDB ledger on purpose, recovers it in *Azure* from the last validated checkpoint, replays only what was lost, and seals the result in signed evidence that can be verified offline.

</div>

<div align="center">

![AWS](https://img.shields.io/badge/AWS-Cloud%20Infrastructure-FF9900?style=for-the-badge&logo=amazonwebservices&logoColor=white)
![Azure](https://img.shields.io/badge/Azure-Recovery%20Environment-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Python](https://img.shields.io/badge/Python-Workload%20%26%20Verification-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containerized%20Workload-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![KMS](https://img.shields.io/badge/KMS-Signed_Evidence-FF9900?style=flat-square)

</div>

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
Before a controlled failure test executes, three security boundaries must pass:

- IAM isolation
- Evidence storage protection
- Requester / Approver separation

A failed or incomplete check blocks execution. The gate result is retained as part of the evidence record.

**3. Evidence Integrity**
JSON artifacts are canonicalized using RFC 8785, hashed with SHA-256, and signed using AWS KMS asymmetric ECDSA P-256. Evidence is stored in S3 with Object Lock protection.

**4. Independent Offline Verification**
A separate verifier checks the evidence package against a pinned trusted public key. It uses no AWS or Azure SDKs and requires no cloud account access.
Tampered evidence returns `INVALID`. Missing mandatory evidence returns `INCOMPLETE`.
A valid signature confirms the integrity of the signed content and its verification against the trusted public key. It does not establish that the original source data was truthful.

## From Werk to Cloud: I Went To Find The Problem.

I went to BMW Group Plant Leipzig on purpose, not to work on the line, but to see it through a security and resilience lens: where does a system break when one dependency disappears? I saw it when a whole line went quiet because one part didn't arrive, with everything else ready and still nothing moving, and it was never about a broken machine, it was about dependence. That is exactly how the cloud fails. Perfect code, healthy infrastructure, green deployment and the business stops the moment one critical service disappears. In Leipzig it was a physical part. In AutoForge it is access to an *AWS* DynamoDB ledger.

So I built AutoForge to prove it, not to claim it. I built a test supplier payment system in *AWS*, blocked its DynamoDB access, restored the last checkpoint in *Azure*, replayed only the missing payments, checked for missing or duplicate payments, and sealed the result in a signed evidence file that can be verified offline. Because neither a plan nor a deployment proves anything - only a tested, measured and independently verifiable recovery does.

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

## Business Flow

It is a supplier payment flow, with real business rules and test data.

It follows one invoice from start to finish:

- Invoice arrives and is validated
- Reference and amount are checked for consistency
- Duplicates are detected and blocked
- Invoice is approved or rejected
- Payment instruction is created
- Payment moves through its states
- Settlement is recorded
- Idempotency prevents the same payment from being counted twice
- After a cloud failure, the ledger is reconciled — what survived, what is missing, what came back twice

No real ERP, no banking network, no real money. Only controlled test records, so the test proves the logic, not the integration.

The point is not to run payments. The point is to prove that after a failure, the payment flow can still be trusted.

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

Azure is not treated as a demo environment. It is built to the same security standard as Faza 1, with identity, network, and validation designed as one system. Identity is built on Entra ID RBAC, PIM, and Managed Identity, with no long-lived secrets and no standing privileged access. The Four-Eyes control model from Faza 1 is carried into Azure, not reinvented. The network is segmented with VNet and NSG enforcement, with Private Endpoint for Blob Storage and Key Vault for secrets and keys, so checkpoints remain isolated, protected, and access-controlled before recovery is ever attempted. Validation is enforced through Terraform and Checkov, with GitHub Actions and OIDC keyless deployment, under a fail-closed rule: a policy violation blocks deployment, and uncertainty is never reported as success. A missing artifact becomes INCOMPLETE. An API error becomes UNVERIFIABLE. It never becomes a PASS.

### From Technical Proof To Regulatory Evidence

Faza 1 proved what happened. Faza 2 proves what it means for assessment. One versioned matrix connects each requirement - ISO/IEC 27001, TISAX / VDA ISA, NIS2, GDPR, CRA - to its control, its test, its evidence, and its limitation. Where evidence is missing, it says missing. Where the law must decide, it says NEEDS_ASSESSMENT. AutoForge does not issue certifications, TISAX labels, or audit guarantees. What it gives an auditor is rarer: a signed, independently verifiable record of what was tested, what passed, what failed, and what remains untested.

---

## Why This Exists

A deployment is not a recovery. AutoForge exists for a different standard - prove the business survived, prove every transaction, prove the evidence itself - because for Automotive, Finance, Insurance and Energy, one cloud dependency cannot be allowed to stop the business. If that dependency fails, the question is not whether you have a plan. The question is whether you can prove it worked.