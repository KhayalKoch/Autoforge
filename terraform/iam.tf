variable "iam_alert_email" {
  description = "Email for break-glass alerts"
  type        = string
}

variable "evidence_bucket" {
  description = "S3 bucket where evidence objects live, e.g. autoforge-evidence-dev"
  type        = string
}

module "iam" {
  source = "../modules/02-access-control"

  evidence_bucket = var.evidence_bucket

  providers = {
    aws = aws.workload
  }

  trusted_principal_arns = var.iam_trusted_principal_arns
  alert_email            = var.iam_alert_email
}

output "iam_role_arns" {
  value = module.iam.role_arns
}