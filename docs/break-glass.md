# Break-Glass Procedure

**Role:** `autoforge-breakglass` (workload account)
**Owner:** AutoForge Security Owner
**Status:** Active
**Review cycle:** Quarterly, and after every use
**Control reference (formalized in FAZA 2 Regulatory Mapping Matrix):** ISO/IEC 27001:2022 A.5.18, A.8.2, A.8.15, A.8.16
**FAZA 1:** Identity, Approval & Evidence Protection

## Purpose

The break-glass role gives a named person time-limited emergency access for
**investigation and containment** when normal access paths cannot resolve an
active security incident. It is not an administrator role and is not a
shortcut for convenience.

## What the role can and cannot do

| Can | Cannot |
|---|---|
| Read IAM, S3 configuration, KMS metadata, EC2, CloudTrail | Stop, delete or modify CloudTrail, Config, GuardDuty, Security Hub |
| Disable a leaked access key, remove a console login | Create IAM users, roles, policies |
| Block public access on a bucket, change a bucket policy | Delete objects, buckets, log groups |
| Stop a compromised EC2 instance | Delete or disable KMS keys |
| | Leave the AWS Organization |

The role is additionally capped by the AutoForge permission boundary. Even in
an emergency the evidence trail cannot be altered.

## When to use it

Use it only if **all** are true:

1. A security incident is confirmed or strongly suspected (for example leaked
   credentials, public exposure of protected data, compromised workload).
2. Containment or investigation is blocked because normal roles are unavailable
   or lack the required emergency action.
3. Delay would increase impact.
4. An incident ID exists.

Do **not** use it for: routine administration, deployments, debugging,
convenience, or testing outside a scheduled drill.

## Who approves

| Step | Who |
|---|---|
| Declares the incident, issues the incident ID | Incident Commander |
| Approves break-glass use | Security Lead (must be a different person than the user) |
| Uses the role | Responder named in the incident record |

**Rule:** the requester and the approver are never the same person.

> Lab note: in this single-owner lab environment the owner acts in all roles
> and the rule is followed procedurally. In the product, approval is enforced
> technically through the Approval Gate (Faza 1 - Identity, Approval & Evidence Protection).

## Technical guards

| Guard | Enforced by |
|---|---|
| MFA required | Trust policy `aws:MultiFactorAuthPresent` |
| MFA must be fresh (under 15 min) | Trust policy `aws:MultiFactorAuthAge < 900` |
| Incident ID required | Trust policy `sts:RoleSessionName` must match `INC-*` |
| Maximum session 1 hour | Role `max_session_duration` |
| Audit trail untouchable | Explicit Deny + permission boundary |
| Every use alerted | EventBridge rule -> SNS (KMS-encrypted) -> email |

## Procedure

1. Incident Commander creates the incident ID: `INC-YYYYMMDD-NN`.
2. Security Lead approves and records it in the break-glass log below.
3. Responder assumes the role with fresh MFA and the incident ID as session name:

```
   aws sts assume-role --role-arn arn:aws:iam::<ACCOUNT>:role/autoforge/autoforge-breakglass ^
     --role-session-name INC-YYYYMMDD-NN ^
     --serial-number arn:aws:iam::<MGMT>:mfa/<DEVICE> --token-code <CODE>
```
4. Security Lead receives the automatic alert and confirms it matches the
   approved incident. **An alert without a matching approval is treated as a
   security incident itself.**
5. Responder performs only the actions required for containment or investigation.
6. Responder ends the session when done (sessions expire after 1 hour).

## Post-use verification (within 24 hours)

Performed by the Security Auditor role (a person other than the responder
where possible).

- [ ] Alert email was received and matches an approved incident ID
- [ ] All session actions reviewed:
  `aws cloudtrail lookup-events --lookup-attributes AttributeKey=Username,AttributeValue=INC-YYYYMMDD-NN`
- [ ] The AssumeRole event shows MFA (`serialNumber` present in requestParameters)
- [ ] No attempt to change CloudTrail, Config, GuardDuty, Security Hub, KMS
      (check for `AccessDenied` events: denied tampering attempts are findings)
- [ ] Source IP is expected
- [ ] Every change made during the session is listed and justified
- [ ] Temporary changes (for example a stopped instance) are reverted or formally accepted
- [ ] Potentially exposed credentials are rotated
- [ ] Entry completed in the break-glass log
- [ ] Post-incident review scheduled

## Drills

The procedure is tested every quarter with a drill (incident ID `INC-DRILL-*`
is not allowed; drills use real format IDs flagged as drills in the log).
A procedure that is never rehearsed does not work at 3 a.m.

## Break-glass log

| Date | Incident ID | User | Approved by | Reason | Actions taken | Verified by | Drill? |
|---|---|---|---|---|---|---|---|
| | | | | | | | |