
output "vpc_id" {
  description = "Identificador de la VPC de desarrollo"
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
  description = "ARN del rol IAM del proceso ETL"
  value       = module.iam.etl_role_arn
}

output "etl_s3_read_policy_arn" {
  description = "ARN de la politica IAM de lectura S3"
  value       = module.iam.etl_s3_read_policy_arn
}
