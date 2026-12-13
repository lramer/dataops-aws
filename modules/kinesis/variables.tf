
variable "environment" {
  description = "Entorno de despliegue de la infraestructura"
  type        = string
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "dataops"
}

variable "shard_count" {
  description = "Cantidad de shards del Kinesis Data Stream"
  type        = number
  default     = 2

  validation {
    condition     = var.shard_count >= 2 && floor(var.shard_count) == var.shard_count
    error_message = "La cantidad de shards debe ser un numero entero mayor o igual a 2."
  }
}

variable "retention_period" {
  description = "Periodo de retencion de los eventos en horas"
  type        = number
  default     = 24
}

variable "kms_key_id" {
  description = "Identificador de la clave KMS utilizada por Kinesis"
  type        = string
  default     = "alias/aws/kinesis"
}
