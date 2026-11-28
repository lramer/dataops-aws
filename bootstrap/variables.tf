variable "aws_region" {
  description = "Region AWS utilizada para bootstrap"
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Nombre del bucket S3 para Terraform State"
  type        = string
  default     = "dataops-terraform-state"
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB para state locking"
  type        = string
  default     = "dataops-terraform-locks"
}
