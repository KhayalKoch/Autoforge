# AutoForge - Kurzfassung

## Was ist AutoForge?
AutoForge beweist, dass ein Geschäftsprozess nach einem kontrollierten Cloud-Ausfall korrekt wiederhergestellt werden kann.

Ein AWS-Workload verliert absichtlich den Zugriff auf DynamoDB. Azure stellt den letzten validierten Checkpoint wieder her, spielt nur verlorene Transaktionen erneut ab und versiegelt das Ergebnis in signierten Nachweisen, die offline verifiziert werden können.

## Warum AutoForge?
Bei BMW Group Plant Leipzig habe ich gesehen, wie eine ganze Linie stillsteht, weil ein einziges Teil fehlt. In der Cloud ist es genauso: Ein Dienst fällt aus, und das Geschäft stoppt. AutoForge beweist, dass Recovery nicht nur geplant, sondern getestet, gemessen und unabhängig verifiziert werden kann.

## Status
- FAZA 0 - Cloud Foundation: Verifiziert
- FAZA 1 - Identity, Approval & Evidence Protection: Verifiziert, 8/8 Tests bestanden
- FAZA 2 - Complete MVP: In Bearbeitung

## Was wurde gebaut?
- AWS Organisation mit 4 Accounts, SCP-Guardrails, Terraform, Budget-Kontrolle
- 5 IAM-Rollen mit Least Privilege, Four-Eyes Approval Gate, Break-Glass mit MFA + Alert
- Geschützter Evidence-Speicher: S3, KMS, Object Lock
- Recovery-Test: Checkpoint, Replay, Reconciliation, RTO/RPO-Messung
- Nachweis-Paket: SHA-256, AWS KMS ECDSA P-256, RFC 8785, Offline-Verifier
- Regulatory Mapping: ISO/IEC 27001, TISAX / VDA ISA, NIS2, GDPR, CRA

## Was wurde getestet?
- Self-Approval abgelehnt
- Unautorisierter Zugriff abgelehnt
- Doppelte Genehmigung abgelehnt
- Abgelaufene Anfrage abgelehnt
- Unautorisierte Evidence-Löschung abgelehnt
- Break-Glass-Alert ausgelöst

## Schwerpunkte
AWS Security | Azure Security | Terraform | Python | IAM | Container Security | Evidence Integrity | Recovery Testing

## Vollständige Dokumentation
[README.md](README.md)