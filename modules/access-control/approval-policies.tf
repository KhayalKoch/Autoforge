# Day 11 - Approval Gate

resource "aws_iam_role" "approval_lambda" {
  name = "${var.name_prefix}-approval-gate-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.name_prefix}-approval-gate-lambda-role"
    Project     = var.name_prefix
    Environment = "dev"
    Phase       = "Phase-1-Day-11"
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_policy" "approval_lambda" {
  name = "${var.name_prefix}-approval-gate-lambda-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem"
        ]
        Resource = aws_dynamodb_table.approval_requests.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "arn:aws:s3:::${var.evidence_bucket}/tenants/*"
      }
    ]
  })

  tags = {
    Name        = "${var.name_prefix}-approval-gate-lambda-policy"
    Project     = var.name_prefix
    Environment = "dev"
    Phase       = "Phase-1-Day-11"
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "approval_lambda" {
  role       = aws_iam_role.approval_lambda.name
  policy_arn = aws_iam_policy.approval_lambda.arn
}


