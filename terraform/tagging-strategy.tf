# ============================================
# AutoForge - Tagging Strategy
# Days 6-7: Mandatory Tagging for Resources
# ============================================

# TAG POLICY
# Defines the approved tag keys and allowed values across the AutoForge AWS Organization.

resource "aws_organizations_policy" "tag_policy" {
  name        = "AutoForge-Tag-Policy"
  description = "Defines standardized Project, Owner, DataClassification, and Environment tags for AutoForge resources."
  type        = "TAG_POLICY"

  content = <<CONTENT
{
  "tags": {
    "Project": {
      "tag_key": {
        "@@assign": "Project"
      },
      "tag_value": {
        "@@assign": [
          "AutoForge"
        ]
      }
    },
    "Environment": {
      "tag_key": {
        "@@assign": "Environment"
      },
      "tag_value": {
        "@@assign": [
          "dev",
          "staging",
          "prod"
        ]
      }
    },
    "Owner": {
      "tag_key": {
        "@@assign": "Owner"
      }
    },
    "DataClassification": {
      "tag_key": {
        "@@assign": "DataClassification"
      },
      "tag_value": {
        "@@assign": [
          "Public",
          "Internal",
          "Confidential",
          "StrictlyConfidential"
        ]
      }
    }
  }
}
CONTENT
}

# Attach the Tag Policy to the Organization root
resource "aws_organizations_policy_attachment" "attach_tag_policy" {
  policy_id = aws_organizations_policy.tag_policy.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}


# SCP-06 - DENY UNTAGGED RESOURCE CREATION
# Prevents EC2 resources from being created without the required
# Project and Environment tags.
#
# NOTE: The original version of this SCP also tried to enforce tags on
# "s3:CreateBucket". That rule was REMOVED, because the S3 CreateBucket
# API never accepts tags inside the creation request itself (tags are
# always applied afterwards via a separate PutBucketTagging call - this
# is true for the AWS Console, CLI, and Terraform alike). Enforcing a
# "Null = true" condition on a tag that can never be present at request
# time makes the rule permanently unsatisfiable, blocking ALL S3 bucket
# creation, by anyone, through any tool. EC2 does not have this
# limitation, so DenyEC2WithoutTags remains valid and enforced.

resource "aws_organizations_policy" "deny_no_tags" {
  name        = "SCP-06-DenyUntaggedResources"
  description = "Prevents EC2 resources from being created without required Project and Environment tags."
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DenyEC2WithoutTags"
        Effect = "Deny"

        Action = [
          "ec2:RunInstances"
        ]

        Resource = [
          "arn:aws:ec2:*:*:instance",
          "arn:aws:ec2:*:*:volume"
        ]

        Condition = {
          Null = {
            "aws:RequestTag/Project"     = "true"
            "aws:RequestTag/Environment" = "true"
          }
        }
      }
    ]
  })
}

# Attach SCP-06 to the Organization root
resource "aws_organizations_policy_attachment" "attach_deny_no_tags" {
  policy_id = aws_organizations_policy.deny_no_tags.id
  target_id = data.aws_organizations_organization.org.roots[0].id
}