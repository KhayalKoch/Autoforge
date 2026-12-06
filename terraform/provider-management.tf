provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "AutoForge"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "autoforge-management"
      TISAX       = "true"
    }
  }
}







