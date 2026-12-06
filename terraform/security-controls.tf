# ============================================
# AutoForge - Security Control Policies (SCPs)
# Day 4-5: First SCPs - Protective Wall
# ============================================

data "aws_organizations_organization" "org" {}

# SCP-01: Deny disabling of security services
resource "aws_organizations_policy" "deny_disable_security_services" {
  name        = "SCP-01-DenyDisableSecurityServices"
  description = "Denies stopping/deleting CloudTrail, Config, GuardDuty, Security Hub"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyDisableSecurityServices"
        Effect = "Deny"
        Action = [
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "config:DeleteConfigRule",
          "config:DeleteConfigurationRecorder",
          "config:DeleteDeliveryChannel",
          "guardduty:DeleteDetector",
          "securityhub:DisableSecurityHub"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "attach_deny_disable_security" {
  policy_id = aws_organizations_policy.deny_disable_security_services.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}

# SCP-02: Deny unencrypted S3 uploads
# Two separate rules: (1) wrong encryption type, (2) encryption header missing entirely
resource "aws_organizations_policy" "deny_unencrypted_upload" {
  name        = "SCP-02-DenyUnencryptedUpload"
  description = "Only allows S3 uploads encrypted with KMS"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyWrongEncryptionType"
        Effect   = "Deny"
        Action   = "s3:PutObject"
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "aws:kms"
          }
        }
      },
      {
        Sid      = "DenyMissingEncryptionHeader"
        Effect   = "Deny"
        Action   = "s3:PutObject"
        Resource = "*"
        Condition = {
          Null = {
            "s3:x-amz-server-side-encryption" = "true"
          }
        }
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "attach_deny_unencrypted_upload" {
  policy_id = aws_organizations_policy.deny_unencrypted_upload.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}

# SCP-03: Deny KMS key deletion
resource "aws_organizations_policy" "deny_kms_delete" {
  name        = "SCP-03-DenyKMSDelete"
  description = "Denies scheduling deletion/deleting alias of KMS keys - ransomware protection"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyKMSDelete"
        Effect = "Deny"
        Action = [
          "kms:ScheduleKeyDeletion",
          "kms:DeleteAlias"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "attach_deny_kms_delete" {
  policy_id = aws_organizations_policy.deny_kms_delete.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}

# SCP-04: Deny leaving the organization
resource "aws_organizations_policy" "deny_leaving_organization" {
  name        = "SCP-04-DenyLeavingOrganization"
  description = "Denies accounts from leaving the Organization"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyLeavingOrganization"
        Effect   = "Deny"
        Action   = "organizations:LeaveOrganization"
        Resource = "*"
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "attach_deny_leaving_organization" {
  policy_id = aws_organizations_policy.deny_leaving_organization.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}

# SCP-05: Deny root user activity
resource "aws_organizations_policy" "deny_root_activity" {
  name        = "SCP-05-DenyRootActivity"
  description = "Denies all actions by the root user - daily work should be done with regular users"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyRootActivity"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          Bool = {
            "aws:PrincipalIsRootUser" = "true"
          }
        }
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "attach_deny_root_activity" {
  policy_id = aws_organizations_policy.deny_root_activity.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}