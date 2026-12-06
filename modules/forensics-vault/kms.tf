data "aws_caller_identity" "current" {}

resource "aws_kms_key" "this" {
  description             = "AutoForge forensics vault key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.key.json
  tags = {
    Project = "AutoForge"
    Module  = "03-forensics-vault"
  }
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.bucket_name}"
  target_key_id = aws_kms_key.this.key_id
}