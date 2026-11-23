
data "aws_iam_policy_document" "etl_s3_read" {
  statement {
    sid    = "ReadDataObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "arn:aws:s3:::${var.data_bucket_name}/*"
    ]
  }

  statement {
    sid    = "ListDataBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      "arn:aws:s3:::${var.data_bucket_name}"
    ]
  }
}

resource "aws_iam_policy" "etl_s3_read" {
  name        = "dataops-dev-etl-s3-read"
  description = "Permite leer objetos de un bucket S3 especifico"
  policy      = data.aws_iam_policy_document.etl_s3_read.json

  tags = {
    Project     = "dataops-aws"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

data "aws_iam_policy_document" "etl_assume_role" {
  statement {
    sid     = "AllowGlueService"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "etl_role" {
  name               = "dataops-dev-etl-role"
  description        = "Rol IAM para procesos ETL con acceso limitado a S3"
  assume_role_policy = data.aws_iam_policy_document.etl_assume_role.json

  tags = {
    Project     = "dataops-aws"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "etl_s3_read" {
  role       = aws_iam_role.etl_role.name
  policy_arn = aws_iam_policy.etl_s3_read.arn
}
