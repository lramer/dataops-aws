provider "aws" {
  region = var.aws_region
}

module "network" {
  source = "../../modules/network"

  environment          = var.environment
  aws_region           = var.aws_region
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "iam" {
  source = "../../modules/iam"

  environment      = var.environment
  data_bucket_name = aws_s3_bucket.data.id
  data_prefix      = var.data_prefix
}

resource "aws_s3_bucket" "data" {
  bucket        = var.data_bucket_name
  force_destroy = false

  tags = {
    Project     = "dataops-aws"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Streaming"
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket = aws_s3_bucket.data.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id

  versioning_configuration {
    status = "Enabled"
  }
}
module "kinesis" {
  source = "../../modules/kinesis"

  environment      = var.environment
  project_name     = "dataops"
  shard_count      = 2
  retention_period = 24
  kms_key_id       = "alias/aws/kinesis"

  data_bucket_arn  = aws_s3_bucket.data.arn
  ingestion_prefix = "ingesta/"
  error_prefix     = "errores/"
}