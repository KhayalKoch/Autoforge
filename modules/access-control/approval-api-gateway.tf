# DAY-11

resource "aws_apigatewayv2_api" "approval" {
  name          = "${var.name_prefix}-approval-api"
  protocol_type = "HTTP"

  tags = {
    Name        = "${var.name_prefix}-approval-api"
    Project     = var.name_prefix
    Environment = "dev"
    Faza        = "Faza-1-Day-11"
    ManagedBy   = "terraform"
  }
}

resource "aws_apigatewayv2_authorizer" "jwt" {
  api_id           = aws_apigatewayv2_api.approval.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  name             = "${var.name_prefix}-jwt-authorizer"

  jwt_configuration {
    issuer   = "https://cognito-idp.${var.region}.amazonaws.com/${aws_cognito_user_pool.approval.id}"
    audience = [aws_cognito_user_pool_client.approval_client.id]
  }
}

resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.approval.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.approval_gate.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "post_request" {
  api_id             = aws_apigatewayv2_api.approval.id
  route_key          = "POST /request"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_route" "get_request" {
  api_id             = aws_apigatewayv2_api.approval.id
  route_key          = "GET /request/{id}"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_route" "post_approve" {
  api_id             = aws_apigatewayv2_api.approval.id
  route_key          = "POST /approve/{id}"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_route" "post_reject" {
  api_id             = aws_apigatewayv2_api.approval.id
  route_key          = "POST /reject/{id}"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_route" "get_access" {
  api_id             = aws_apigatewayv2_api.approval.id
  route_key          = "GET /access/{id}"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
}

resource "aws_apigatewayv2_stage" "prod" {
  api_id      = aws_apigatewayv2_api.approval.id
  name        = "prod"
  auto_deploy = true

  tags = {
    Name        = "${var.name_prefix}-approval-api-prod"
    Project     = var.name_prefix
    Environment = "dev"
    Faza        = "Faza-1-Day-11"
    ManagedBy   = "terraform"
  }
}