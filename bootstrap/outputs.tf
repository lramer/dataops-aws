
output "terraform_state_bucket_name" {
  description = "Nombre del bucket S3 para el estado de Terraform"
  value       = aws_s3_bucket.terraform_state.id
}

output "terraform_state_bucket_arn" {
  description = "ARN del bucket S3 para el estado de Terraform"
  value       = aws_s3_bucket.terraform_state.arn
}

output "aws_region" {
  description = "Region AWS utilizada para bootstrap"
  value       = var.aws_region
}

output "terraform_locks_table_name" {
  description = "Nombre de la tabla DynamoDB para el bloqueo del estado"
  value       = aws_dynamodb_table.terraform_locks.name
}
