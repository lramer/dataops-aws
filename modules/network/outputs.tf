
output "vpc_id" {
  description = "Identificador de la VPC de datos"
  value       = aws_vpc.data_vpc.id
}

output "private_subnet_ids" {
  description = "Identificadores de las subredes privadas"
  value = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]
}

output "private_route_table_id" {
  description = "Identificador de la tabla de rutas privada"
  value       = aws_route_table.private.id
}

output "s3_vpc_endpoint_id" {
  description = "Identificador del Gateway Endpoint para S3"
  value       = aws_vpc_endpoint.s3.id
}
