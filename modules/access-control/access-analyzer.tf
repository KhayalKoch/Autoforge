resource "aws_accessanalyzer_analyzer" "account" {
  analyzer_name = "${var.name_prefix}-account-analyzer"
  type          = "ACCOUNT"
}