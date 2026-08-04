<div align="center">

# AutoForge

### Automotive Cloud Security & GRC on AWS - Automated Threat Detection, Forensics & Audit-Ready Compliance (TISAX, C5, ISO 27001, SOC 2, NIS2, DORA)

*"From Werk to Cloud: Codifying Automotive Quality into Automated AWS Security."*

</div>

<div align="center">

![AWS](https://img.shields.io/badge/AWS-Cloud%20Security-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![S3](https://img.shields.io/badge/S3%20%2B%20KMS-Data%20Protection-569A31?style=for-the-badge&logo=amazons3&logoColor=white)
![IAM](https://img.shields.io/badge/IAM%20%2B%20SCP-Access%20Control-232F3E?style=for-the-badge&logo=amazoniam&logoColor=white)
![CloudTrail](https://img.shields.io/badge/CloudTrail-Forensics-4682B4?style=for-the-badge)
![GuardDuty](https://img.shields.io/badge/GuardDuty-Threat%20Detection-CC0000?style=for-the-badge)
![Security Hub](https://img.shields.io/badge/Security%20Hub-Posture%20Monitoring-8B0000?style=for-the-badge)
![Lambda](https://img.shields.io/badge/Lambda-Evidence%20Engine-FF9900?style=for-the-badge&logo=awslambda&logoColor=white)
![Defender](https://img.shields.io/badge/Defender%20for%20Cloud-Multi--Cloud-0089D6?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Compliance](https://img.shields.io/badge/Compliance-TISAX%20%7C%20C5%20%7C%20ISO27001%20%7C%20SOC2%20%7C%20NIS2%20%7C%20DORA-6f42c1?style=for-the-badge)

</div>

<div align="center">

![AutoForge](visuals/autoforge-architecture.jpg)

</div>

---

## How It Stops Real Attacks

- **Zero Trust Enforcement**: No standing admin. SCPs + Permission Boundaries block privilege escalation by design, not by policy.
- **Threat Detection**: GuardDuty + Custom Analytics designed to flag exfiltration, crypto-mining, and privilege escalation within minutes of occurrence.
- **Immutable Forensics**: CloudTrail → KMS-encrypted, WORM-locked S3. Evidence survives even if an attacker gains Global Admin.
- **Incident Response**: Automated playbooks for S3 exfiltration & IAM compromise, built for fast triage and containment.
- **DevSecOps Gate**: Terraform + tfsec + Checkov. A non-compliant resource never reaches AWS.
- **Audit-Ready by Design**: One-click evidence export mapped to TISAX, C5, SOC 2, NIS2, DORA — replacing what's normally weeks of manual audit prep.
- **Production-Grade Lab**: A multi-account AWS Organization modeled after a real automotive enterprise structure, not a single-account demo.

## From Werk to Cloud

AutoForge started from a simple observation during my time at BMW Group Werk Leipzig: nothing gets approved without being checked, logged, and accounted for. Inspired by their focus on traceability and quality gates, I asked what happens when you apply that same manufacturing excellence to an AWS account and built zero-trust around it.

*"The result is a live AWS lab environment with automated security controls covering threat detection, forensics, and audit-ready compliance evidence validated through real test scenarios and mapped to TISAX, C5, ISO 27001, SOC 2, NIS2, and DORA."*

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
| Audit evidence collection | Manual, ad hoc | Automated, continuous, on-demand PDF export |
| Change accountability | No centralized trail | Full CloudTrail + Config history, org-wide |
| Threat visibility | None | Continuous GuardDuty + Security Hub monitoring |
| Incident response | Undefined | 3 documented, tested playbooks with defined containment steps |
| IaC risk | Unchecked | Every change scanned pre-merge (tfsec, checkov) |

## What It Actually Does

### 01. Prototype Protection
**AWS S3 + KMS + Object Lock**

Automotive IP is high-value and hard to replace, so this module is built around one goal: nothing gets deleted, altered, or held ransom without a trace. It combines server-side KMS encryption, S3 Object Lock (WORM), versioning, and tightly scoped access policies.

### 02. Access Control & Identity Security
**AWS Organizations + SCPs + IAM Access Analyzer + Secrets Manager**

Most cloud breaches trace back to identity, not infrastructure, so this is where least privilege gets enforced. Service Control Policies restrict what accounts can do at the root level, IAM Access Analyzer flags overly broad permissions, Secrets Manager handles rotation, and region restrictions close off unused attack surface.

### 03. Forensics Vault
**AWS CloudTrail + AWS Config**

Every serious security question eventually comes down to: *who changed what, when, and from where?* This module makes sure there's always an answer organization-wide CloudTrail logging, full configuration history, and the ability to reconstruct a timeline for any change.

### 04. Threat Detection & Security Monitoring
**Amazon GuardDuty + AWS Security Hub**

Continuous monitoring for the things that actually matter: credential compromise, suspicious API calls, malware behavior, privilege escalation attempts, and unauthorized access patterns, all consolidated into a single security posture view.

### 05. Evidence Automation Engine
**AWS Lambda Compliance Evidence Generator**

Audit prep is usually the most manual, most dreaded part of compliance work. This module automates it, collecting findings continuously and generating an audit-ready `SOC2_Evidence_Report.pdf` on its own, cutting down the scramble before every audit cycle.

### 06. Multi-Cloud Posture
**Microsoft Defender for Cloud integration**

Most real environments aren't single-cloud, so this module connects the AWS account to Defender for Cloud and compares posture side by side, AWS Security Hub Secure Score against Microsoft Secure Score to see how the same environment scores across two different frameworks.

## Real-World Validation

Controls in this project aren't just deployed, they've been exercised against real conditions, not just written to pass a checklist:

*Controlled credential-exposure test*: a scoped-down, zero-permission IAM key was deliberately exposed to observe real-world scanning/exploitation attempts in the wild, with a hard billing alarm as a safety limit. The resulting GuardDuty finding was handled end-to-end using the `IR-02-iam-credential-leak.md` playbook detection, triage, containment, and evidence preservation, all logged with timestamps.
*Live exposure monitoring*: internet-facing resources in the lab are routinely scanned by automated bots within minutes of going live, generating genuine (not scripted) GuardDuty and Security Hub findings.
*Findings*: Response timelines, and remediation evidence from these exercises are stored in `/evidence`.

This keeps the project closer to a live security operations exercise than a static configuration demo.

## Compliance Traceability Matrix

| Control | Framework Requirement | Evidence Artifact |
|---|---|---|
| S3 encryption + Object Lock | TISAX (Data Protection), ISO 27001 A.8.24 | `/evidence/s3-encryption-config.json` |
| IAM least privilege (SCPs, Access Analyzer) | C5 IDM-01, ISO 27001 A.5.15 | `/evidence/iam-access-analyzer-report.pdf` |
| Org-wide CloudTrail + Config | SOC 2 CC7.2, DORA Art.9 | `/evidence/cloudtrail-config-summary.json` |
| GuardDuty + Security Hub monitoring | NIS2 Art.21, SOC 2 CC7.1 | `/evidence/guardduty-findings-export.csv` |
| Automated evidence generation | SOC 2 CC4.1, ISO 27001 A.5.35 | `SOC2_Evidence_Report.pdf` |
| Incident response playbooks | NIS2 Art.23, DORA Art.17 | `/playbooks/IR-*.md` + `/evidence/ir-02-timeline.md` |

Full framework-by-framework mapping documents live in `/compliance`.

## Cloud Security Architecture

```
autoforge
├── modules/       6 control modules (01-prototype-protection → 06-multi-cloud-posture)
├── terraform/     tagging strategy + security controls
├── .github/       CI/CD security scans (terraform-validate, tfsec, checkov)
├── playbooks/     3 incident response runbooks (IR-01 → IR-03)
├── compliance/    framework mappings (TISAX, ISO27001, SOC2, NIS2, DORA, C5)
├── docs/          architecture, STRIDE threat model, project write-up
├── diagrams/
├── evidence/
└── README.md
```