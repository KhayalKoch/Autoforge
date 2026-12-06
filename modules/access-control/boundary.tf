locals {
  boundary_name = "${var.name_prefix}-permission-boundary"
  boundary_arn  = "arn:aws:iam::${local.account_id}:policy${var.role_path}${local.boundary_name}"
  app_role_arn  = "arn:aws:iam::${local.account_id}:role${var.app_role_path}*"
}

data "aws_iam_policy_document" "boundary" {

  statement {
    sid    = "CeilingReadSecurityPlane"
    effect = "Allow"
    actions = [
      "cloudtrail:LookupEvents", "cloudtrail:Describe*", "cloudtrail:Get*", "cloudtrail:List*",
      "config:Describe*", "config:Get*", "config:List*",
      "guardduty:Describe*", "guardduty:Get*", "guardduty:List*",
      "securityhub:Describe*", "securityhub:Get*", "securityhub:List*",
      "access-analyzer:Get*", "access-analyzer:List*",
      "logs:Describe*", "logs:Get*", "logs:FilterLogEvents",
      "logs:StartQuery", "logs:StopQuery", "logs:GetQueryResults",
      "iam:Get*", "iam:List*",
      "kms:Describe*", "kms:List*", "kms:GetKeyPolicy", "kms:GetKeyRotationStatus",
      "s3:GetBucket*", "s3:ListAllMyBuckets",
      "ec2:Describe*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "CeilingApprovalApiInvoke"
    effect    = "Allow"
    actions   = ["execute-api:Invoke"]
    resources = ["arn:aws:execute-api:${var.region}:${local.account_id}:*"]
  }

  statement {
    sid       = "CeilingWriteOwnLogs"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["arn:aws:logs:${var.region}:${local.account_id}:log-group:/aws/lambda/${var.name_prefix}-*:*"]
  }

  statement {
    sid    = "CeilingProjectBuckets"
    effect = "Allow"
    actions = [
      "s3:GetObject", "s3:GetObjectVersion", "s3:PutObject", "s3:ListBucket",
      "s3:PutBucketPolicy", "s3:PutBucketPublicAccessBlock",
    ]
    resources = [
      "arn:aws:s3:::${var.name_prefix}-*",
      "arn:aws:s3:::${var.name_prefix}-*/*",
    ]
  }

  statement {
    sid    = "CeilingProjectTables"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem", "dynamodb:BatchGetItem", "dynamodb:PutItem", "dynamodb:UpdateItem",
      "dynamodb:Query", "dynamodb:Scan", "dynamodb:DescribeTable",
    ]
    resources = [
      "arn:aws:dynamodb:${var.region}:${local.account_id}:table/${var.name_prefix}-*",
      "arn:aws:dynamodb:${var.region}:${local.account_id}:table/${var.name_prefix}-*/index/*",
    ]
  }

  statement {
    sid    = "CeilingKeyUsage"
    effect = "Allow"
    actions = [
      "kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey*",
      "kms:Sign", "kms:Verify", "kms:GetPublicKey",
    ]
    resources = [
      "arn:aws:kms:${var.region}:${local.account_id}:key/*",
    ]
  }

  statement {
    sid       = "CeilingProjectSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = ["arn:aws:secretsmanager:${var.region}:${local.account_id}:secret:${var.name_prefix}/*"]
  }

  statement {
    sid    = "CeilingEmergencyContainment"
    effect = "Allow"
    actions = [
      "iam:UpdateAccessKey", "iam:DeleteLoginProfile",
      "ec2:StopInstances", "ec2:ModifyInstanceAttribute", "ec2:ModifyNetworkInterfaceAttribute",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DenyIamPrivilegeEscalation"
    effect = "Deny"
    actions = [
      "iam:CreateUser", "iam:CreateRole", "iam:CreatePolicy",
      "iam:CreatePolicyVersion", "iam:SetDefaultPolicyVersion",
      "iam:DeletePolicy", "iam:DeletePolicyVersion",
      "iam:AttachUserPolicy", "iam:AttachRolePolicy", "iam:AttachGroupPolicy",
      "iam:PutUserPolicy", "iam:PutRolePolicy", "iam:PutGroupPolicy",
      "iam:DetachUserPolicy", "iam:DetachRolePolicy", "iam:DetachGroupPolicy",
      "iam:DeleteUserPolicy", "iam:DeleteRolePolicy",
      "iam:AddUserToGroup", "iam:CreateAccessKey",
      "iam:CreateLoginProfile", "iam:UpdateLoginProfile",
      "iam:UpdateAssumeRolePolicy", "iam:PassRole",
      "iam:PutUserPermissionsBoundary", "iam:PutRolePermissionsBoundary",
      "iam:DeleteUserPermissionsBoundary", "iam:DeleteRolePermissionsBoundary",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DenyAuditAndKeyTampering"
    effect = "Deny"
    actions = [
      "cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail",
      "cloudtrail:PutEventSelectors",
      "config:StopConfigurationRecorder", "config:DeleteConfigurationRecorder",
      "config:DeleteDeliveryChannel",
      "guardduty:DeleteDetector", "securityhub:DisableSecurityHub",
      "kms:PutKeyPolicy", "kms:ScheduleKeyDeletion", "kms:DisableKey",
      "s3:BypassGovernanceRetention", "s3:PutBucketObjectLockConfiguration",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DenyDataDestruction"
    effect = "Deny"
    actions = [
      "s3:DeleteObject", "s3:DeleteObjectVersion", "s3:DeleteBucket",
      "dynamodb:DeleteItem", "dynamodb:DeleteTable",
      "logs:DeleteLogGroup", "logs:DeleteLogStream",
      "secretsmanager:DeleteSecret",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "DenyOrganizationAndAccountChanges"
    effect    = "Deny"
    actions   = ["organizations:*", "account:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "boundary" {
  name        = local.boundary_name
  path        = var.role_path
  description = "AutoForge permission boundary: maximum permissions for bounded roles"
  policy      = data.aws_iam_policy_document.boundary.json
}

data "aws_iam_policy_document" "role_creator" {

  statement {
    sid       = "CreateRoleOnlyWithBoundary"
    effect    = "Allow"
    actions   = ["iam:CreateRole"]
    resources = [local.app_role_arn]

    condition {
      test     = "StringEquals"
      variable = "iam:PermissionsBoundary"
      values   = [local.boundary_arn]
    }
  }

  statement {
    sid       = "ChangeRolePoliciesOnlyOnBoundedRoles"
    effect    = "Allow"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy", "iam:PutRolePolicy", "iam:DeleteRolePolicy"]
    resources = [local.app_role_arn]

    condition {
      test     = "StringEquals"
      variable = "iam:PermissionsBoundary"
      values   = [local.boundary_arn]
    }
  }

  statement {
    sid    = "ManageLifecycleInsideAppPath"
    effect = "Allow"
    actions = [
      "iam:DeleteRole", "iam:UpdateAssumeRolePolicy", "iam:UpdateRole",
      "iam:TagRole", "iam:UntagRole", "iam:GetRole", "iam:GetRolePolicy",
      "iam:ListRolePolicies", "iam:ListAttachedRolePolicies", "iam:ListRoleTags",
    ]
    resources = [local.app_role_arn]
  }

  statement {
    sid       = "ReadPolicyCatalog"
    effect    = "Allow"
    actions   = ["iam:ListRoles", "iam:ListPolicies", "iam:GetPolicy", "iam:GetPolicyVersion", "iam:ListPolicyVersions"]
    resources = ["*"]
  }

  statement {
    sid    = "DenyRoleChangesWithoutBoundary"
    effect = "Deny"
    actions = [
      "iam:CreateRole", "iam:AttachRolePolicy", "iam:DetachRolePolicy",
      "iam:PutRolePolicy", "iam:DeleteRolePolicy",
    ]
    resources = ["arn:aws:iam::${local.account_id}:role/*"]

    condition {
      test     = "StringNotEquals"
      variable = "iam:PermissionsBoundary"
      values   = [local.boundary_arn]
    }
  }

  statement {
    sid       = "DenyBoundaryRemoval"
    effect    = "Deny"
    actions   = ["iam:DeleteRolePermissionsBoundary", "iam:DeleteUserPermissionsBoundary"]
    resources = ["*"]
  }

  statement {
    sid       = "DenyBoundarySwap"
    effect    = "Deny"
    actions   = ["iam:PutRolePermissionsBoundary"]
    resources = ["*"]

    condition {
      test     = "StringNotEquals"
      variable = "iam:PermissionsBoundary"
      values   = [local.boundary_arn]
    }
  }

  statement {
    sid       = "DenyBoundaryPolicyEdits"
    effect    = "Deny"
    actions   = ["iam:CreatePolicyVersion", "iam:SetDefaultPolicyVersion", "iam:DeletePolicy", "iam:DeletePolicyVersion"]
    resources = [local.boundary_arn]
  }
}