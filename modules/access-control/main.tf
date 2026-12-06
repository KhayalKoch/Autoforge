locals {
  roles = {
    requester = {
      description = "AutoForge: creates file access requests, cannot touch logs, KMS, S3 or IAM"
      trust       = data.aws_iam_policy_document.human_trust.json
      policy      = data.aws_iam_policy_document.requester.json
      bounded     = true
    }
    approver = {
      description = "AutoForge: approves or rejects requests, cannot create requests or fetch files"
      trust       = data.aws_iam_policy_document.human_trust.json
      policy      = data.aws_iam_policy_document.approver.json
      bounded     = true
    }
    evidence-lambda = {
      description = "AutoForge: execution role of the Evidence Engine Lambda"
      trust       = data.aws_iam_policy_document.lambda_trust.json
      policy      = data.aws_iam_policy_document.evidence_lambda.json
      bounded     = true
    }
    security-auditor = {
      description = "AutoForge: read-only security auditor"
      trust       = data.aws_iam_policy_document.human_trust.json
      policy      = data.aws_iam_policy_document.security_auditor.json
      bounded     = true
    }
    breakglass = {
      description = "AutoForge: emergency role, fresh MFA required, cannot tamper with audit trail"
      trust       = data.aws_iam_policy_document.breakglass_trust.json
      policy      = data.aws_iam_policy_document.breakglass.json
      bounded     = true
    }
    # Intentionally NOT bounded: it must be able to call iam:CreateRole, which the
    # boundary denies. Its power is limited by conditions in its own policy instead.
    role-creator = {
      description = "AutoForge: delegated admin, creates only bounded roles under the app path"
      trust       = data.aws_iam_policy_document.human_trust.json
      policy      = data.aws_iam_policy_document.role_creator.json
      bounded     = false
    }
  }
}

resource "aws_iam_policy" "this" {
  for_each = local.roles

  name        = "${var.name_prefix}-${each.key}-policy"
  path        = var.role_path
  description = each.value.description
  policy      = each.value.policy
}

resource "aws_iam_role" "this" {
  for_each = local.roles

  name                 = "${var.name_prefix}-${each.key}"
  path                 = var.role_path
  description          = each.value.description
  assume_role_policy   = each.value.trust
  max_session_duration = var.max_session_duration
  permissions_boundary = each.value.bounded ? aws_iam_policy.boundary.arn : null
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = local.roles

  role       = aws_iam_role.this[each.key].name
  policy_arn = aws_iam_policy.this[each.key].arn
}