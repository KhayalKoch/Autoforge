resource "aws_accessanalyzer_analyzer" "organization" {
  analyzer_name = "autoforge-org-analyzer"
  type          = "ORGANIZATION"
}

output "org_analyzer_arn" {
  value = aws_accessanalyzer_analyzer.organization.arn
}