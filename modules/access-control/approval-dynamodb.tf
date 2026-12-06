# DAY-11
# TTL intentionally disabled - approval decisions are audit trail and must never be auto-deleted.
resource "aws_dynamodb_table" "approval_requests" {
  name                        = "${var.name_prefix}-approval-requests"
  billing_mode                = "PAY_PER_REQUEST"
  hash_key                    = "request_id"
  deletion_protection_enabled = true

  attribute {
    name = "request_id"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name        = "${var.name_prefix}-approval-requests"
    Project     = var.name_prefix
    Environment = "dev"
    Faza       = "Faza-1-Day-11"
    ManagedBy   = "terraform"
  }
}