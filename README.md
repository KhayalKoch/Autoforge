<div align="center">

# AutoForge

### Automotive Cloud Security & GRC on AWS - Automated Threat Detection, Forensics & Audit-Ready Compliance (TISAX, C5, ISO 27001, SOC 2, NIS2, DORA)

*"From Werk to Cloud: Codifying Automotive Quality into Automated AWS Security."*

</div>

<div align="center">

![AWS](https://img.shields.io/badge/AWS-Security%20Lab-FF9900?style=for-the-badge&logo=amazonwebservices&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![MITRE](https://img.shields.io/badge/MITRE-ATT&CK%20Mapped-FF0000?style=for-the-badge)
![S3 KMS](https://img.shields.io/badge/S3%20%2B%20KMS-Object%20Lock-569A31?style=flat-square)
![IAM SCP](https://img.shields.io/badge/IAM-SCP%20Guardrails-232F3E?style=flat-square)
![CloudTrail](https://img.shields.io/badge/CloudTrail-Immutable%20Forensics-4682B4?style=flat-square)
![GuardDuty](https://img.shields.io/badge/GuardDuty-Live%20Detection-CC0000?style=flat-square)
![Security Hub](https://img.shields.io/badge/Security%20Hub-CIS%20Benchmark-8B0000?style=flat-square)
![Lambda](https://img.shields.io/badge/Lambda-Evidence%20Engine-FF9900?style=flat-square)
![CI/CD](https://img.shields.io/badge/CI%2FCD-tfsec%20%2B%20checkov-2E8B57?style=flat-square)
![Compliance](https://img.shields.io/badge/Compliance-TISAX%20%7C%20C5%20%7C%20ISO27001%20%7C%20SOC2%20%7C%20NIS2%20%7C%20DORA-6f42c1?style=for-the-badge)

</div>

<div align="center">

![AutoForge](visuals/autoforge-architecture.jpg)

</div>

---

## How It Stops Real Attacks

- **Prototype IP Protection:** S3 + KMS + Object Lock (WORM) + Versioning - No delete, no ransom, no silent modification
- **Zero Trust Identity:** Org-wide SCPs, Permission Boundaries, IAM Access Analyzer, Secrets Manager rotation
- **Immutable Forensics Vault:** Organization CloudTrail + Config + KMS-encrypted WORM S3
- **Continuous Threat Detection:** GuardDuty + Security Hub with MITRE ATT&CK mapped detections
- **Evidence Integrity & Chain of Custody:** Every artifact SHA-256 hashed, KMS-signed, stored under Object Lock
- **Audit-Ready by Design:** On-demand Lambda-generated Evidence Pack mapped to 6 frameworks
- **Real-World Validated:** Tested against live bot scanning and controlled credential exposure - not scripted demos
- **Mapped to 6 Frameworks:** TISAX, C5, ISO 27001, SOC 2, NIS2, DORA with full traceability matrix

## From Werk to Cloud

AutoForge started from a simple observation during my time at BMW Group Werk Leipzig: nothing gets approved without being checked, logged, and accounted for. Inspired by their focus on traceability and quality gates, I asked what happens when you apply that same manufacturing excellence to an AWS account and built zero-trust around it.

*"The result is a live AWS lab environment with automated security controls covering threat detection, forensics, and audit-ready compliance evidence validated through real test scenarios"*

## Security Architecture

```
    BMW Manufacturing Excellence
                │
                ▼
      AWS Organizations
          Guardrail SCPs
                │
                ▼
 IAM + Access Analyzer + Secrets Manager
                │
                ▼
      S3 + KMS + Object Lock
                │
                ▼
     CloudTrail + AWS Config
                │
                ▼
    GuardDuty + Security Hub
                │
                ▼
     Lambda Evidence Engine
                │
                ▼
    Automated Compliance Reports
```

## From Cyber Incident to Business Risk

| Area | Before | After AutoForge |
|---|---|---|
| Audit evidence collection | Manual, ad hoc | Automated, continuous, on-demand evidence pack |
| Evidence integrity | Unverifiable | SHA-256 + KMS-signed, Object Lock protected |
| Change accountability | No centralized trail | Full CloudTrail + Config history, org-wide |
| Threat visibility | None | Continuous GuardDuty + Security Hub monitoring |
| Incident response | Undefined | 3 documented, tested playbooks with defined containment steps |
| IaC risk | Unchecked | Every change scanned pre-merge (tfsec, checkov) |

## What It Actually Does

### 01. Prototype Protection - AWS S3 + KMS + Object Lock
Automotive IP (CAD artifacts, design documents, test data, prototype media) is high-value and hard to replace. This module ensures nothing gets deleted, altered, or held ransom without a trace: server-side KMS encryption, S3 Object Lock (WORM) in COMPLIANCE mode, versioning, MFA-Delete protection, and tightly scoped bucket policies.

### 02. Access Control & Identity Security - Organizations + SCPs + Access Analyzer + Secrets Manager
Most cloud breaches trace back to identity, not infrastructure. Service Control Policies restrict accounts at the root level (e.g., denying disabling of CloudTrail/Config/GuardDuty, denying unencrypted uploads, denying KMS key deletion), IAM Access Analyzer flags overly broad and unused permissions, Secrets Manager handles rotation, and region restrictions close off unused attack surface.

### 03. Forensics Vault - CloudTrail + AWS Config
Every serious security question comes down to: *who changed what, when, and from where?* Organization-wide CloudTrail logging, full configuration history, and timeline reconstruction for any change ensure there is always an answer.

### 04. Threat Detection & Security Monitoring - GuardDuty + Security Hub
Continuous monitoring for credential compromise, suspicious API calls, malware behavior, privilege escalation, and unauthorized access patterns - consolidated into a single posture view via Security Hub.

### 05. Evidence Automation Engine — Lambda Compliance Evidence Generator
Audit prep is usually the most manual part of compliance work. This module collects findings continuously and generates an audit-ready `SOC2_Evidence_Pack.pdf` on demand.

**Evidence Integrity & Chain of Custody.** Every artifact is registered in a manifest with a SHA-256 hash, generator identity, timestamp, and KMS signature, then stored under S3 Object Lock so it cannot be altered after creation:

```json
{
  "evidence_id": "autoforge-soc2-2026-08-04-001",
  "generated_at": "2026-08-04T12:00:00Z",
  "generator": "lambda-evidence-engine",
  "framework": "SOC2",
  "artifact": "SOC2_Evidence_Pack.pdf",
  "sha256": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "signed_with": "kms:arn:aws:kms:eu-central-1:123456789012:key/abcd-1234",
  "storage": { "object_lock_mode": "COMPLIANCE", "retention_days": 2555 }
}
```

### 06. Multi-Cloud Posture (Experimental) - Microsoft Defender for Cloud
Connects the AWS account to Defender for Cloud and compares AWS Security Hub Secure Score against Microsoft Secure Score side by side. *Note: scoring methodologies differ across vendors; this comparison is directional, not a one-to-one equivalence.*

## Threat Model - MITRE ATT&CK Mapping

Controls, detections, and playbooks are mapped to adversary behavior. Full mapping lives in `docs/threat-model-MITRE-ATTACK.md`.

| Scenario | Tactic | Technique (ID) | Detection | Response / Evidence |
|---|---|---|---|---|
| Automated bot scanning of internet-facing resources | Reconnaissance | Active Scanning (T1595) | GuardDuty, Security Hub | Continuous monitoring evidence |
| Exposed IAM credential probed in the wild | Credential Access / Initial Access | Unsecured Credentials (T1552), Valid Accounts (T1078) | GuardDuty credential findings, CloudTrail | `IR-02-iam-credential-leak.md` |
| Privilege escalation via overly broad IAM policies | Privilege Escalation | Abuse Elevation Control Mechanism (T1548) | IAM Access Analyzer, GuardDuty | SCP guardrails, analyzer reports |
| Attempted access/exfiltration of prototype IP in S3 | Collection / Exfiltration | Data from Cloud Storage (T1530), Exfiltration over Web Service (T1567) | GuardDuty S3 Protection, CloudTrail data events, Object Lock | `IR-01-s3-exfiltration.md` |
| Malware / suspicious execution on compute | Execution | Command and Scripting Interpreter (T1059) | GuardDuty Malware Protection | Containment per playbooks |
| Attempt to disable logging or detection | Defense Evasion | Impair Defenses (T1562) | SCP denies + CloudTrail API history | Immutable logs, alerting |
| Persistence via new IAM user / root account use | Persistence | Create Account (T1136), Valid Accounts (T1078) | CloudTrail, GuardDuty | `IR-03-guardduty-root-compromise.md` |

## Real-World Validation

Controls in this project aren't just deployed — they've been exercised against real conditions:

- **Controlled credential-exposure test:** a scoped-down, zero-permission IAM key was deliberately exposed to observe real-world scanning/exploitation attempts. Safety controls: zero attached permissions, billing alarm + budget threshold, isolated test account, full logging. The resulting GuardDuty finding was handled end-to-end with `IR-02-iam-credential-leak.md` - detection, triage, containment, and evidence preservation, all logged with timestamps.
- **Live exposure monitoring:** internet-facing lab resources are routinely scanned by automated bots within minutes of going live, generating genuine GuardDuty and Security Hub findings.
- Findings, response timelines, and remediation evidence are stored in `/evidence` with integrity manifests.

## Compliance Traceability Matrix

| Control | Framework Requirement | Evidence Artifact |
|---|---|---|
| S3 encryption + Object Lock | TISAX (Data Protection), ISO 27001:2022 A.8.24 | `/evidence/s3-encryption-config.json` |
| IAM least privilege (SCPs, Access Analyzer) | BSI C5 IDM-01, ISO 27001:2022 A.5.15 | `/evidence/iam-access-analyzer-report.pdf` |
| Org-wide CloudTrail + Config | SOC 2 CC7.2, DORA Art. 9 | `/evidence/cloudtrail-config-summary.json` |
| GuardDuty + Security Hub monitoring | NIS2 Art. 21, SOC 2 CC7.1 | `/evidence/guardduty-findings-export.csv` |
| Automated evidence generation | SOC 2 CC4.1, ISO 27001:2022 A.5.34 | `SOC2_Evidence_Pack.pdf` + manifest |
| Incident response playbooks | NIS2 Art. 23, DORA Art. 17 | `/playbooks/IR-*.md` + `/evidence/ir-02-timeline.md` |

Framework notes: TISAX mappings follow VDA ISA 6.0 (assessment-based); ISO mappings follow ISO/IEC 27001:2022 / 27002:2022; NIS2 per Directive (EU) 2022/2555; DORA per Regulation (EU) 2022/2554 (included for automotive-adjacent regulated/financial scenarios). Full framework-by-framework mappings live in `/compliance`.

## Cloud Security Architecture

```
autoforge/
├── modules/ (01-prototype → 06-multi-cloud)
├── terraform/ (backend, SCPs, tagging)
├── .github/ (validate, tfsec, checkov)
├── playbooks/ (IR-01 s3, IR-02 iam-leak, IR-03 root)
├── compliance/ (MATRIX + TISAX, C5, ISO27001, SOC2, NIS2, DORA)
├── docs/ (architecture, MITRE-ATT&CK, werk-to-cloud)
├── evidence/ + manifests/ (configs, findings, IR timeline, PDF + hash)
├── diagrams/
├── SECURITY.md
└── README.md
```

## Deployment, Cost & Operational Guardrails

- Deployed as a cost-controlled lab: AWS Budgets + billing alarms, GuardDuty data sources scoped to the lab, log retention limits, and S3 lifecycle policies.
- CI/CD scans every Terraform change pre-merge (`terraform validate`, `tfsec`, `checkov`).
- Evidence samples published in this repository are **redacted**; production-grade evidence remains in immutable storage.

## License & Security

See `LICENSE` and `SECURITY.md` for usage terms and responsible disclosure guidance.