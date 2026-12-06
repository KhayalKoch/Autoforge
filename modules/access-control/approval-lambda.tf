# Day 11 - Approval Gate

data "archive_file" "approval_lambda" {
  type        = "zip"
  source_dir  = "${path.module}/approval-gate/lambda"
  output_path = "${path.module}/approval-gate/lambda.zip"
}

resource "aws_lambda_function" "approval_gate" {
  function_name = "${var.name_prefix}-approval-gate"
  role          = aws_iam_role.approval_lambda.arn
  handler       = "app.handler"
  runtime       = "python3.12"
  timeout       = 15
  memory_size   = 256

  filename         = data.archive_file.approval_lambda.output_path
  source_code_hash = data.archive_file.approval_lambda.output_base64sha256

  environment {
    variables = {
      TABLE_NAME            = aws_dynamodb_table.approval_requests.name
      EVIDENCE_BUCKET       = var.evidence_bucket
      EVIDENCE_PREFIX       = "tenants/"
      REQUEST_TTL_SECONDS   = tostring(var.request_ttl_seconds)
      PRESIGNED_URL_SECONDS = tostring(var.presigned_url_seconds)
    }
  }

  tags = {
    Name        = "${var.name_prefix}-approval-gate"
    Project     = var.name_prefix
    Environment = "dev"
    Faza       = "Faza-1-Day-11"
    ManagedBy   = "terraform"
  }
}

resource "aws_lambda_permission" "approval_apigw" {
  statement_id  = "AllowAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.approval_gate.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.approval.execution_arn}/*/*"
}