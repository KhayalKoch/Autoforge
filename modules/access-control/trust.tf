data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}

# Humans: specific principals, MFA mandatory
data "aws_iam_policy_document" "human_trust" {
  statement {
    sid     = "AssumeWithMfa"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = var.trusted_principal_arns
    }

    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }
  }
}

# Break-glass: MFA must be present AND fresh, AND an incident ID must be declared
data "aws_iam_policy_document" "breakglass_trust" {
  statement {
    sid     = "AssumeWithFreshMfaAndIncidentId"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = var.trusted_principal_arns
    }

    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }

    condition {
      test     = "NumericLessThan"
      variable = "aws:MultiFactorAuthAge"
      values   = ["900"]
    }

    # Session name must look like INC-20261006-01, so every use is tied to an incident
    condition {
      test     = "StringLike"
      variable = "sts:RoleSessionName"
      values   = ["INC-*"]
    }
  }
}

# Machines: only the Lambda service
data "aws_iam_policy_document" "lambda_trust" {
  statement {
    sid     = "LambdaAssume"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}