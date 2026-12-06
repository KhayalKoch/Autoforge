output "role_arns" {
  value = { for key, role in aws_iam_role.this : key => role.arn }
}

output "policy_arns" {
  value = { for key, policy in aws_iam_policy.this : key => policy.arn }
}

output "boundary_arn" {
  value = aws_iam_policy.boundary.arn
}

output "account_analyzer_arn" {
  value = aws_accessanalyzer_analyzer.account.arn
}

output "breakglass_topic_arn" {
  value = aws_sns_topic.breakglass_alerts.arn
}

# Day 11 - Approval Gate outputs

output "approval_api_base_url" {
  description = "HTTP API base URL for Day 11 Approval Gate"
  value       = aws_apigatewayv2_stage.prod.invoke_url
}

output "approval_dynamodb_table" {
  description = "Approval requests audit table"
  value       = aws_dynamodb_table.approval_requests.name
}

output "approval_cognito_user_pool_id" {
  description = "Cognito User Pool ID for Day 11"
  value       = aws_cognito_user_pool.approval.id
}

output "approval_cognito_client_id" {
  description = "Cognito App Client ID for Day 11"
  value       = aws_cognito_user_pool_client.approval_client.id
}

output "approval_lambda_name" {
  description = "Lambda function name for Day 11"
  value       = aws_lambda_function.approval_gate.function_name
}