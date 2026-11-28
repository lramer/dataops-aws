variable "environment" {
  description = "Nombre del entorno de infraestructura"
  type        = string
}

variable "data_bucket_name" {
  description = "Nombre del bucket S3 de datos"
  type        = string
}

variable "data_prefix" {
  description = "Prefijo autorizado para los datos de streaming"
  type        = string
}
