variable "environment" {
  description = "Nombre del entorno de infraestructura"
  type        = string
}

variable "aws_region" {
  description = "Region AWS donde se despliega la red"
  type        = string
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC de datos"
  type        = string
}

variable "private_subnet_cidrs" {
  description = "Bloques CIDR de las dos subredes privadas"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Se deben definir exactamente dos subredes privadas."
  }
}

variable "availability_zones" {
  description = "Zonas de disponibilidad de las subredes privadas"
  type        = list(string)

  validation {
    condition = (
      length(var.availability_zones) == 2 &&
      length(distinct(var.availability_zones)) == 2
    )
    error_message = "Se requieren dos zonas de disponibilidad diferentes."
  }
}
