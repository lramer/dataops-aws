
variable "data_bucket_name" {
  description = "Nombre del bucket S3 de datos al que accedera el proceso ETL"
  type        = string

  validation {
    condition     = length(trimspace(var.data_bucket_name)) > 0
    error_message = "El nombre del bucket de datos no puede estar vacio."
  }
}
