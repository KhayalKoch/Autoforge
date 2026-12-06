locals {
  api_arn_prefix = "arn:aws:execute-api:${var.region}:${local.account_id}"

  sensitive_planes = [
    "logs:*", "cloudtrail:*", "config:*", "guardduty:*", "securityhub:*",
    "access-analyzer:*", "kms:*", "s3:*", "secretsmanager:*", "dynamodb:*",
    "iam:*", "organizations:*",
  ]
}

data "aws_iam_policy_document" "requester" {
  statement {
    sid     = "CreateRequestAndCollectApprovedAccess"
    effect  = "Allow"
    actions = ["execute-api:Invoke"]
    resources = [
      "${local.api_arn_prefix}:*/*/POST/request",
      "${local.api_arn_prefix}:*/*/GET/access/*",
    ]
  }

  statement {
    sid       = "DenySensitivePlanes"
    effect    = "Deny"
    actions   = local.sensitive_planes
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "approver" {
  statement {
    sid     = "DecideRequests"
    effect  = "Allow"
    actions = ["execute-api:Invoke"]
    resources = [
      "${local.api_arn_prefix}:*/*/POST/approve/*",
      "${local.api_arn_prefix}:*/*/POST/reject/*",
    ]
  }

  statement {
    sid       = "DenySensitivePlanes"
    effect    = "Deny"
    actions   = local.sensitive_planes
    resources = ["*"]
  }

  statement {
    sid     = "SeparationOfDutiesNoRequestNoAccess"
    effect  = "Deny"
    actions = ["execute-api:Invoke"]
    resources = [
      "${local.api_arn_prefix}:*/*/POST/request",
      "${local.api_arn_prefix}:*/*/GET/access/*",
    ]
  }
}

data "aws_iam_policy_document" "evidence_lambda" {
  statement {
    sid     = "WriteOwnLogs"
    effect  = "Allow"
    actions = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = [
      "arn:aws:logs:${var.region}:${local.account_id}:log-group:/aws/lambda/${var.name_prefix}-evidence-*:*",
    ]
  }

  statement {
    sid    = "AllowForensicsVaultWrite"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "kms:GenerateDataKey"
    ]
    resources = [
      "arn:aws:s3:::${var.evidence_bucket}/*",
      var.forensics_kms_key_arn
    ]
  }

  statement {
    sid    = "DenyDestructiveAndTamperingActions"
    effect = "Deny"
    actions = [
      "s3:DeleteObject", "s3:DeleteObjectVersion", "s3:DeleteBucket", "s3:PutBucketPolicy",
      "kms:PutKeyPolicy", "kms:ScheduleKeyDeletion", "kms:DisableKey",
      "logs:DeleteLogGroup", "logs:DeleteLogStream",
      "cloudtrail:StopLogging", "cloudtrail:DeleteTrail",
      "config:StopConfigurationRecorder", "config:DeleteConfigurationRecorder",
      "iam:*", "organizations:*",
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "security_auditor" {
  statement {
    sid    = "ReadSecurityTelemetry"
    effect = "Allow"
    actions = [
      "cloudtrail:LookupEvents", "cloudtrail:Describe*", "cloudtrail:Get*", "cloudtrail:List*",
      "config:Describe*", "config:Get*", "config:List*",
      "guardduty:Describe*", "guardduty:Get*", "guardduty:List*",
      "securityhub:Describe*", "securityhub:Get*", "securityhub:List*",
      "access-analyzer:Get*", "access-analyzer:List*",
      "logs:Describe*", "logs:Get*", "logs:FilterLogEvents", "logs:StartQuery", "logs:GetQueryResults",
      "iam:Get*", "iam:List*",
      "kms:Describe*", "kms:List*", "kms:GetKeyPolicy", "kms:GetKeyRotationStatus",
      "s3:GetBucket*", "s3:ListAllMyBuckets",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AllowForensicsVaultRead"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject"
    ]
    resources = [
      "arn:aws:s3:::${var.evidence_bucket}",
      "arn:aws:s3:::${var.evidence_bucket}/*"
    ]
  }

  statement {
    sid    = "AllowForensicsKeyDecrypt"
    effect = "Allow"
    actions = [
      "kms:Decrypt"
    ]
    resources = [
      var.forensics_kms_key_arn
    ]
  }

  statement {
    sid    = "DenyAnyModification"
    effect = "Deny"
    actions = [
      "s3:Put*", "s3:Delete*",
      "kms:Put*", "kms:Create*", "kms:Disable*", "kms:ScheduleKeyDeletion",
      "logs:Delete*", "logs:Put*",
      "cloudtrail:Stop*", "cloudtrail:Delete*", "cloudtrail:Update*", "cloudtrail:Put*",
      "config:Delete*", "config:Stop*", "config:Put*",
      "iam:Create*", "iam:Delete*", "iam:Put*", "iam:Attach*", "iam:Detach*", "iam:Update*",
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "breakglass" {
  statement {
    sid    = "EmergencyInvestigationAndContainment"
    effect = "Allow"
    actions = [
      "iam:Get*", "iam:List*", "iam:UpdateAccessKey", "iam:DeleteLoginProfile",
      "s3:GetBucket*", "s3:ListBucket", "s3:PutBucketPolicy", "s3:PutBucketPublicAccessBlock",
      "ec2:Describe*", "ec2:StopInstances", "ec2:ModifyInstanceAttribute",
      "ec2:ModifyNetworkInterfaceAttribute",
      "cloudtrail:LookupEvents", "logs:Describe*", "logs:Get*", "logs:FilterLogEvents",
      "kms:Describe*", "kms:List*", "kms:GetKeyPolicy",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "NeverTamperWithAuditTrail"
    effect = "Deny"
    actions = [
      "cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail",
      "cloudtrail:PutEventSelectors",
      "config:StopConfigurationRecorder", "config:DeleteConfigurationRecorder",
      "config:DeleteDeliveryChannel",
      "guardduty:DeleteDetector", "securityhub:DisableSecurityHub",
      "kms:ScheduleKeyDeletion", "kms:DisableKey",
      "s3:DeleteObject", "s3:DeleteObjectVersion", "s3:DeleteBucket",
      "logs:DeleteLogGroup", "logs:DeleteLogStream",
      "organizations:LeaveOrganization",
    ]
    resources = ["*"]
  }
}