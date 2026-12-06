# Day 10: S3 Object Lock

## Objective
The objective of this test is to verify that AWS S3 Object Lock protects evidence object versions against permanent deletion during their configured retention periods.

## Test Environment
- AWS Region: eu-central-1
- Test data: Synthetic evidence
- GOVERNANCE bucket: <GOVERNANCE_TEST_BUCKET>
- COMPLIANCE bucket: <COMPLIANCE_TEST_BUCKET>
- Retention period: 1 day
- Versioning: Enabled
- Object Lock: Enabled

## GOVERNANCE Mode
Tested operations:
- Dedicated test bucket creation with Object Lock enabled.
- Versioning verification.
- Object Lock configuration verification.
- Synthetic evidence upload.
- Retention metadata verification.
- Protected object version deletion attempt.
- Explicit GOVERNANCE bypass attempt.
- Object version listing.

Actual result:
- Protected version deletion without bypass: DENIED - "Access Denied because object protected by object lock."
- Bypass attempt with --bypass-governance-retention: SUCCESS - VersionId <DELETED_VERSION_ID> deleted.
- Original protected version <REMAINING_VERSION_ID> remained.

Interpretation: GOVERNANCE allows authorized bypass. Bypass requires s3:BypassGovernanceRetention permission.

## COMPLIANCE Mode
Tested operations:
- Separate test bucket creation.
- Versioning verification.
- Object Lock configuration verification.
- Synthetic evidence upload.
- Retention metadata verification.
- Protected version deletion attempt.
- Bypass deletion attempt.
- Delete marker behavior verification.

Actual result:
- Protected version deletion without bypass: DENIED
- Bypass attempt: DENIED - "Access Denied because object protected by object lock."
- Protected version <REMAINING_VERSION_ID> remained.
- Delete without VersionId created DeleteMarker <DELETE_MARKER_ID>, but protected version <REMAINING_VERSION_ID> remained.

Interpretation: COMPLIANCE cannot be bypassed during retention.

## Test Results
| Test | Expected | Actual |
|---|---|---|
| GOVERNANCE bucket creation | Success | PASS |
| GOVERNANCE versioning | Enabled | PASS |
| GOVERNANCE Object Lock | Enabled | PASS |
| GOVERNANCE protected delete | Retention denial | PASS |
| GOVERNANCE bypass | Permission-dependent | PASS - bypass succeeded with permission |
| COMPLIANCE bucket creation | Success | PASS |
| COMPLIANCE versioning | Enabled | PASS |
| COMPLIANCE Object Lock | Enabled | PASS |
| COMPLIANCE protected delete | Retention denial | PASS |
| COMPLIANCE bypass | Retention denial | PASS |
| Delete marker test | Protected version remains | PASS |

## Security Observations
- Object Lock protects individual object versions.
- Versioning allows multiple versions to coexist.
- GOVERNANCE supports authorized retention bypass.
- COMPLIANCE does not support retention bypass.
- A delete marker does not permanently delete the protected object version.
- Object Lock provides retention protection, not proof that evidence content is truthful.

## Limitations
Test uses synthetic data and one-day retention. It does not establish long-term retention policy or compliance certification.

## Conclusion
Test successful. Actual AWS responses confirm expected Object Lock behavior. All outputs preserved in evidence/FAZA 1/DAY 10 - S3 Object Lock/