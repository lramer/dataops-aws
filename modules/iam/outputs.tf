output "etl_role_arn" {
  description = "ARN del rol IAM de procesamiento"
  value       = aws_iam_role.etl_role.arn
}

output "etl_s3_policy_arn" {
  description = "ARN de la politica S3 de procesamiento"
  value       = aws_iam_policy.etl_s3.arn
}

output "audit_role_arn" {
  description = "ARN del rol IAM de auditoria"
  value       = aws_iam_role.audit_role.arn
}

output "audit_policy_arn" {
  description = "ARN de la politica de auditoria"
  value       = aws_iam_policy.audit_read.arn
}
