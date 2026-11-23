
output "etl_s3_read_policy_arn" {
  description = "ARN de la politica IAM de lectura S3"
  value       = aws_iam_policy.etl_s3_read.arn
}

output "etl_role_arn" {
  description = "ARN del rol IAM para procesos ETL"
  value       = aws_iam_role.etl_role.arn
}
