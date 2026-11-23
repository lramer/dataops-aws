
provider "aws" {
  region = "us-east-2"
}

module "network" {
  source = "../../modules/network"
}

module "iam" {
  source           = "../../modules/iam"
  data_bucket_name = aws_s3_bucket.data.id
}

resource "aws_s3_bucket" "data" {
  bucket_prefix = "dataops-dev-data-"
  force_destroy = false
  tags = {
    Project     = "dataops-aws"
    Environment = "dev"
    ManagedBy   = "Terraform"
    Purpose     = "ETL"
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