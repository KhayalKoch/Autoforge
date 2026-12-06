variable "bucket_name" {
  type = string
}
variable "data_classification" {
  type    = string
  default = "confidential"
}
variable "region" {
  type    = string
  default = "eu-central-1"
}
variable "writer_role_arns" {
  type        = list(string)
  description = "EvidenceLambdaRole - only GenerateDataKey"
}
variable "reader_role_arns" {
  type        = list(string)
  description = "SecurityAuditor - only Decrypt"
}
variable "bucket_key_enabled" {
  description = "Enable or disable S3 Bucket Keys for SSE-KMS"
  type        = bool
  default     = false
}