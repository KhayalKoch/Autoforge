# DAY-11

resource "aws_cognito_user_pool" "approval" {
  name = "${var.name_prefix}-approval-pool"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = false
    require_uppercase = true
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  lambda_config {
    pre_token_generation = var.pre_token_lambda_arn

    pre_token_generation_config {
      lambda_arn     = var.pre_token_lambda_arn
      lambda_version = "V2_0"
    }
  }

  tags = {
    Name        = "${var.name_prefix}-approval-pool"
    Project     = var.name_prefix
    Environment = "dev"
    Faza       = "Faza-1-Day-11"
    ManagedBy   = "terraform"
  }
}

resource "aws_cognito_user_pool_client" "approval_client" {
  name = "${var.name_prefix}-approval-client"

  user_pool_id = aws_cognito_user_pool.approval.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH"
  ]

  prevent_user_existence_errors = "ENABLED"
  supported_identity_providers  = ["COGNITO"]
}

resource "aws_cognito_user_group" "requester" {
  name         = "Requester"
  user_pool_id = aws_cognito_user_pool.approval.id
  description  = "Can create requests, cannot approve/reject"
  precedence   = 10
}

resource "aws_cognito_user_group" "approver" {
  name         = "Approver"
  user_pool_id = aws_cognito_user_pool.approval.id
  description  = "Can approve/reject others requests, cannot approve own"
  precedence   = 20
}