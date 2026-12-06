module "forensics_vault" {
  source             = "../modules/03-forensics-vault"
  bucket_name        = "autoforge-evidence-${var.iam_workload_account_id}"
  region             = "eu-central-1"
  writer_role_arns   = [module.iam.role_arns["evidence-lambda"]]
  reader_role_arns   = [module.iam.role_arns["security-auditor"]]
  bucket_key_enabled = false
}
output "evidence_bucket_name" {
  value = module.forensics_vault.bucket_name
}
output "evidence_key_arn" {
  value = module.forensics_vault.key_arn
}