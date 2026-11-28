variable "environment" {
  description = "Nombre del entorno de infraestructura"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "Region AWS del entorno"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC de datos"
  type        = string
  default     = "10.20.0.0/16"
}

variable "private_subnet_cidrs" {
  description = "Bloques CIDR de las subredes privadas"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "availability_zones" {
  description = "Zonas de disponibilidad de las subredes"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "data_bucket_name" {
  description = "Nombre del bucket S3 de datos"
  type        = string
  default     = "dataops-dev-data"
}

variable "data_prefix" {
  description = "Prefijo S3 autorizado para streaming"
  type        = string
  default     = "streaming/"
}
