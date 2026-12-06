# Access Analyzer Findings Review

Analyzer: autoforge-account-analyzer (workload account), autoforge-org-analyzer (management account)
Reviewed: 2026-10-08
Reviewer: AutoForge

| # | Resource | External principal | Intended? | Decision | Reason |
|---|----------|--------------------|-----------|----------|--------|
| 1 | role/autoforge/autoforge-requester | management bootstrap user | Yes | Archive | Human access path, MFA enforced in trust policy, part of TISAX human access design |
| 2 | role/autoforge/autoforge-approver | same | Yes | Archive | Same - approver path, MFA enforced |
| 3 | role/autoforge/autoforge-security-auditor | same | Yes | Archive | Same - read-only audit path |
| 4 | role/autoforge/autoforge-breakglass | same | Yes | Archive | Fresh MFA + incident session name enforced, break-glass runbook exists |
| 5 | role/autoforge/autoforge-role-creator | same | Yes | Archive | Bounded delegated admin, limited to iam:CreateRole with name_prefix |
| 6 | role/OrganizationAccountAccessRole | management account root | Yes | Archive | AWS Organizations default admin role, required for org management |

Org analyzer (autoforge-org-analyzer): 0 findings - expected, all principals inside Organization.

Archive meaning: Not "delete problem", but "we know, justified, risk accepted".