variable "name_prefix" {
  description = "Prefix for all role and policy names"
  type        = string
  default     = "autoforge"
}

variable "region" {
  description = "Region used in resource ARNs"
  type        = string
  default     = "eu-central-1"
}

variable "role_path" {
  description = "IAM path for all AutoForge roles. Day 7 boundary scopes iam:CreateRole to this path."
  type        = string
  default     = "/autoforge/"
}

variable "trusted_principal_arns" {
  description = "IAM users/roles allowed to assume human roles"
  type        = list(string)

  validation {
    condition = length(var.trusted_principal_arns) > 0 && alltrue([
      for arn in var.trusted_principal_arns : can(regex("^arn:aws:iam::[0-9]{12}:(user|role)/", arn))
    ])
    error_message = "Provide at least one specific IAM user or role ARN. Account root is not allowed."
  }
}

variable "max_session_duration" {
  description = "Max role session in seconds"
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "Must be between 3600 and 43200."
  }
}

variable "app_role_path" {
  description = "IAM path where Role Creator may create application roles"
  type        = string
  default     = "/autoforge/app/"
}

variable "alert_email" {
  description = "Email address that receives break-glass alerts"
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be a valid email address."
  }
}

variable "evidence_bucket" {
  description = "S3 bucket where evidence objects live, e.g. autoforge-evidence-dev. Day 11 Lambda only reads tenants/ prefix from this bucket."
  type        = string
}

variable "request_ttl_seconds" {
  description = "How long a PENDING approval request stays valid. After this, it becomes EXPIRED."
  type        = number
  default     = 3600

  validation {
    condition     = var.request_ttl_seconds >= 300 && var.request_ttl_seconds <= 86400
    error_message = "Must be between 300 and 86400."
  }
}

variable "presigned_url_seconds" {
  description = "How long the presigned GET URL stays valid. Day 11 uses 300 seconds = 5 minutes."
  type        = number
  default     = 300

  validation {
    condition     = var.presigned_url_seconds >= 60 && var.presigned_url_seconds <= 900
    error_message = "Must be between 60 and 900."
  }
}

variable "forensics_kms_key_arn" {
  description = "ARN of the forensics vault KMS key"
  type        = string
}

variable "pre_token_lambda_arn" {
  description = "ARN of the pre-token generation Lambda"
  type        = string
}