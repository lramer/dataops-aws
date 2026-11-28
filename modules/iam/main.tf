# Politica de procesamiento

data "aws_iam_policy_document" "etl_s3" {
  statement {
    sid    = "ReadWriteDataObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "arn:aws:s3:::${var.data_bucket_name}/${var.data_prefix}*"
    ]
  }

  statement {
    sid       = "ListDataPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}"]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.data_prefix}*"]
    }
  }
}

resource "aws_iam_policy" "etl_s3" {
  name        = "dataops-${var.environment}-etl-s3"
  description = "Lectura y escritura sobre el prefijo autorizado"
  policy      = data.aws_iam_policy_document.etl_s3.json
}

# Rol de procesamiento

data "aws_iam_policy_document" "etl_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "etl_role" {
  name               = "dataops-${var.environment}-etl-role"
  description        = "Rol de procesamiento de datos"
  assume_role_policy = data.aws_iam_policy_document.etl_assume_role.json
}

resource "aws_iam_role_policy_attachment" "etl_s3" {
  role       = aws_iam_role.etl_role.name
  policy_arn = aws_iam_policy.etl_s3.arn
}

# Politica de auditoria de solo lectura

data "aws_iam_policy_document" "audit_read" {
  statement {
    sid     = "ReadDataObjects"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      "arn:aws:s3:::${var.data_bucket_name}/${var.data_prefix}*"
    ]
  }

  statement {
    sid       = "ListDataPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}"]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.data_prefix}*"]
    }
  }

  statement {
    sid    = "ReadNetworkConfiguration"
    effect = "Allow"

    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeRouteTables",
      "ec2:DescribeVpcEndpoints"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "audit_read" {
  name        = "dataops-${var.environment}-audit-read"
  description = "Politica de auditoria de solo lectura"
  policy      = data.aws_iam_policy_document.audit_read.json
}

# Rol de auditoria

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "audit_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      ]
    }
  }
}

resource "aws_iam_role" "audit_role" {
  name               = "dataops-${var.environment}-audit-role"
  description        = "Rol de auditoria de infraestructura"
  assume_role_policy = data.aws_iam_policy_document.audit_assume_role.json
}

resource "aws_iam_role_policy_attachment" "audit_read" {
  role       = aws_iam_role.audit_role.name
  policy_arn = aws_iam_policy.audit_read.arn
}
