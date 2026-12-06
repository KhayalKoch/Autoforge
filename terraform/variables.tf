variable "aws_region" {
  description = "AWS region for AutoForge"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "organization_root_id" {
  description = "AWS Organization root ID (r-xxxx)."
  type        = string
}

variable "management_account_id" {
  description = "12-digit ID of the AWS Management (payer) account."
  type        = string
}

variable "workload_account_id" {
  description = "12-digit ID of the AWS Workload account (resources are created here)."
  type        = string
}

variable "alert_email" {
  description = "Email address to receive an alert when the break-glass role is used."
  type        = string
}

variable "bucket_suffix" {
  description = "Suffix to ensure uniqueness of the Prototype IP bucket name."
  type        = string
}

variable "iam_workload_account_id" {
  description = "Workload AWS account ID"
  type        = string
}

variable "iam_owner" {
  description = "Value of the Owner tag"
  type        = string
}

variable "iam_trusted_principal_arns" {
  description = "Principals allowed to assume the AutoForge human roles"
  type        = list(string)
}















