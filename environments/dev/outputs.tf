output "vpc_id" {
  description = "Identificador de la VPC"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Identificadores de las subredes privadas"
  value       = module.network.private_subnet_ids
}

output "s3_vpc_endpoint_id" {
  description = "Identificador del Gateway Endpoint S3"
  value       = module.network.s3_vpc_endpoint_id
}

output "etl_role_arn" {
  description = "ARN del rol IAM de procesamiento"
  value       = module.iam.etl_role_arn
}

output "etl_s3_policy_arn" {
  description = "ARN de la politica de procesamiento"
  value       = module.iam.etl_s3_policy_arn
}

output "audit_role_arn" {
  description = "ARN del rol IAM de auditoria"
  value       = module.iam.audit_role_arn
}

output "audit_policy_arn" {
  description = "ARN de la politica de auditoria"
  value       = module.iam.audit_policy_arn
}

output "data_bucket_name" {
  description = "Nombre del bucket S3 de datos"
  value       = aws_s3_bucket.data.id
}

output "kinesis_stream_name" {
  description = "Nombre del Kinesis Data Stream de DEV"
  value       = module.kinesis.stream_name
}

output "kinesis_stream_arn" {
  description = "ARN del Kinesis Data Stream de DEV"
  value       = module.kinesis.stream_arn
}

output "kinesis_shard_count" {
  description = "Cantidad de shards del stream"
  value       = module.kinesis.shard_count
}

output "firehose_role_arn" {
  description = "ARN del rol IAM de Firehose en DEV"
  value       = module.kinesis.firehose_role_arn
}

output "firehose_name" {
  description = "Nombre del Delivery Stream de DEV"
  value       = module.kinesis.firehose_name
}

output "firehose_arn" {
  description = "ARN del Delivery Stream de DEV"
  value       = module.kinesis.firehose_arn
}

output "kinesis_cloudwatch_alarm_names" {
  description = "Alarmas CloudWatch de Kinesis en DEV"
  value       = module.kinesis.cloudwatch_alarm_names
}
