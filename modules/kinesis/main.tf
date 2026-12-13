locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = "${var.project_name}-aws"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Streaming"
  }
}

resource "aws_kinesis_stream" "this" {
  name             = "${local.name_prefix}-stream"
  shard_count      = var.shard_count
  retention_period = var.retention_period

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  encryption_type = "KMS"
  kms_key_id      = var.kms_key_id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-stream"
  })
}
