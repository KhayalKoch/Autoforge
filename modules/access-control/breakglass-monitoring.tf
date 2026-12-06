data "aws_iam_policy_document" "alerts_key" {
  statement {
    sid       = "EnableIamPolicies"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }
  }
  statement {
    sid       = "AllowEventBridgeToPublishEncrypted"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

resource "aws_kms_key" "alerts" {
  description             = "AutoForge: encrypts security alert SNS topics"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.alerts_key.json
}

resource "aws_kms_alias" "alerts" {
  name          = "alias/${var.name_prefix}-alerts"
  target_key_id = aws_kms_key.alerts.key_id
}

resource "aws_sns_topic" "breakglass_alerts" {
  name              = "${var.name_prefix}-breakglass-alerts"
  display_name      = "AutoForge Break-Glass"
  kms_master_key_id = aws_kms_key.alerts.arn
}

data "aws_iam_policy_document" "breakglass_topic" {
  statement {
    sid    = "AccountOwner"
    effect = "Allow"
    actions = [
      "sns:Publish", "sns:Subscribe", "sns:GetTopicAttributes", "sns:SetTopicAttributes",
      "sns:ListSubscriptionsByTopic", "sns:AddPermission", "sns:RemovePermission",
      "sns:DeleteTopic",
    ]
    resources = [aws_sns_topic.breakglass_alerts.arn]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }
  }
  statement {
    sid       = "AllowOnlyBreakGlassRuleToPublish"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.breakglass_alerts.arn]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_event_rule.breakglass_assumed.arn]
    }
  }
}

resource "aws_sns_topic_policy" "breakglass_alerts" {
  arn    = aws_sns_topic.breakglass_alerts.arn
  policy = data.aws_iam_policy_document.breakglass_topic.json
}

resource "aws_sns_topic_subscription" "breakglass_email" {
  topic_arn = aws_sns_topic.breakglass_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_event_rule" "breakglass_assumed" {
  name        = "${var.name_prefix}-breakglass-assumed"
  description = "Fires whenever the BreakGlass role is assumed"

  event_pattern = jsonencode({
    source        = ["aws.sts"]
    "detail-type" = ["AWS API Call via CloudTrail"]
    detail = {
      eventSource = ["sts.amazonaws.com"]
      eventName   = ["AssumeRole"]
      requestParameters = {
        roleArn = [aws_iam_role.this["breakglass"].arn]
      }
    }
  })
}

resource "aws_cloudwatch_event_target" "breakglass_to_sns" {
  rule      = aws_cloudwatch_event_rule.breakglass_assumed.name
  target_id = "sns-breakglass-alerts"
  arn       = aws_sns_topic.breakglass_alerts.arn

  input_transformer {
    input_paths = {
      time     = "$.time"
      account  = "$.account"
      region   = "$.region"
      who      = "$.detail.userIdentity.arn"
      session  = "$.detail.requestParameters.roleSessionName"
      role     = "$.detail.requestParameters.roleArn"
      ip       = "$.detail.sourceIPAddress"
      event_id = "$.detail.eventID"
    }
    input_template = <<-EOT
      {
        "ALERT": "BREAK-GLASS ROLE ASSUMED",
        "time": "<time>",
        "who": "<who>",
        "incident_session": "<session>",
        "role": "<role>",
        "source_ip": "<ip>",
        "account": "<account>",
        "region": "<region>",
        "cloudtrail_event_id": "<event_id>",
        "action_required": "Confirm an approved incident exists for this session name. Procedure: docs/break-glass.md"
      }
    EOT
  }
}

resource "aws_s3_bucket" "trail" {
  bucket        = "${var.name_prefix}-trail-${local.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_policy" "trail" {
  bucket = aws_s3_bucket.trail.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.trail.arn
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.trail.arn}/AWSLogs/${local.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

resource "aws_cloudtrail" "mgmt" {
  name                          = "${var.name_prefix}-mgmt"
  s3_bucket_name                = aws_s3_bucket.trail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  depends_on = [aws_s3_bucket_policy.trail]
}

data "aws_region" "current" {}