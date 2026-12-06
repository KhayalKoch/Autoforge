provider "aws" {
  alias  = "workload"
  region = "eu-central-1"

  assume_role {
    role_arn     = "arn:aws:iam::${var.iam_workload_account_id}:role/OrganizationAccountAccessRole"
    session_name = "autoforge-terraform"
  }

  default_tags {
    tags = {
      Project            = "AutoForge"
      Environment        = "Dev"
      Owner              = var.iam_owner
      DataClassification = "Internal"
      ManagedBy          = "Terraform"
    }
  }
}
















