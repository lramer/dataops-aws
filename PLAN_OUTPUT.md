# Evidencias de despliegue - Pre-entrega 1

## Infraestructura Base con Entorno de Desarrollo e IAM Core

- Fecha: 28/11/2026
- Entorno: LocalStack
- Endpoint: http://localhost:4566
- Region: us-east-1
- Cuenta emulada: 000000000000
- Herramienta de despliegue: tflocal
- Provider AWS: 6.73.0

## Resumen de resultados

- Bootstrap: 5 recursos creados.
- DEV: 17 recursos creados.
- Total: 22 recursos creados.
- Estado remoto almacenado en S3.
- Tabla DynamoDB configurada para state locking.
- VPC con dos subredes privadas.
- Gateway Endpoint para S3 disponible.
- Roles IAM de procesamiento y auditoria.

Las siguientes secciones contienen las salidas reales
de los comandos ejecutados durante el laboratorio.

## 1. Bootstrap - Plan

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...


Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # aws_dynamodb_table.terraform_locks will be created
  + resource "aws_dynamodb_table" "terraform_locks" {
      + arn              = (known after apply)
      + billing_mode     = "PAY_PER_REQUEST"
      + hash_key         = "LockID"
      + id               = (known after apply)
      + name             = "dataops-terraform-locks"
      + read_capacity    = (known after apply)
      + region           = "us-east-1"
      + stream_arn       = (known after apply)
      + stream_label     = (known after apply)
      + stream_view_type = (known after apply)
      + tags             = {
          + "Environment" = "bootstrap"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
        }
      + tags_all         = {
          + "Environment" = "bootstrap"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
        }
      + write_capacity   = (known after apply)

      + attribute {
          + name = "LockID"
          + type = "S"
        }

      + global_secondary_index (known after apply)

      + global_table_witness (known after apply)

      + point_in_time_recovery (known after apply)

      + server_side_encryption (known after apply)

      + ttl (known after apply)

      + warm_throughput (known after apply)
    }

  # aws_s3_bucket.terraform_state will be created
  + resource "aws_s3_bucket" "terraform_state" {
      + acceleration_status         = (known after apply)
      + acl                         = (known after apply)
      + arn                         = (known after apply)
      + bucket                      = "dataops-terraform-state"
      + bucket_domain_name          = (known after apply)
      + bucket_namespace            = (known after apply)
      + bucket_prefix               = (known after apply)
      + bucket_region               = (known after apply)
      + bucket_regional_domain_name = (known after apply)
      + force_destroy               = false
      + hosted_zone_id              = (known after apply)
      + id                          = (known after apply)
      + object_lock_enabled         = (known after apply)
      + policy                      = (known after apply)
      + region                      = "us-east-1"
      + request_payer               = (known after apply)
      + tags                        = {
          + "Environment" = "bootstrap"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
        }
      + tags_all                    = {
          + "Environment" = "bootstrap"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
        }
      + website_domain              = (known after apply)
      + website_endpoint            = (known after apply)

      + cors_rule (known after apply)

      + grant (known after apply)

      + lifecycle_rule (known after apply)

      + logging (known after apply)

      + object_lock_configuration (known after apply)

      + replication_configuration (known after apply)

      + server_side_encryption_configuration (known after apply)

      + versioning (known after apply)

      + website (known after apply)
    }

  # aws_s3_bucket_public_access_block.terraform_state will be created
  + resource "aws_s3_bucket_public_access_block" "terraform_state" {
      + block_public_acls       = true
      + block_public_policy     = true
      + bucket                  = (known after apply)
      + id                      = (known after apply)
      + ignore_public_acls      = true
      + region                  = "us-east-1"
      + restrict_public_buckets = true
    }

  # aws_s3_bucket_server_side_encryption_configuration.terraform_state will be created
  + resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + region = "us-east-1"

      + rule {
          + blocked_encryption_types = (known after apply)
          + bucket_key_enabled       = (known after apply)

          + apply_server_side_encryption_by_default {
              + kms_master_key_id = (known after apply)
              + sse_algorithm     = "AES256"
            }
        }
    }

  # aws_s3_bucket_versioning.terraform_state will be created
  + resource "aws_s3_bucket_versioning" "terraform_state" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + region = "us-east-1"

      + versioning_configuration {
          + mfa_delete = (known after apply)
          + status     = "Enabled"
        }
    }

Plan: 5 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + aws_region                  = "us-east-1"
  + terraform_locks_table_name  = "dataops-terraform-locks"
  + terraform_state_bucket_arn  = (known after apply)
  + terraform_state_bucket_name = (known after apply)

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"

```

## 2. Bootstrap - Apply

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...

aws_s3_bucket.terraform_state: Creating...
aws_dynamodb_table.terraform_locks: Creating...
aws_s3_bucket.terraform_state: Creation complete after 2s [id=dataops-terraform-state]
aws_s3_bucket_public_access_block.terraform_state: Creating...
aws_s3_bucket_versioning.terraform_state: Creating...
aws_s3_bucket_server_side_encryption_configuration.terraform_state: Creating...
aws_s3_bucket_public_access_block.terraform_state: Creation complete after 0s [id=dataops-terraform-state]
aws_s3_bucket_server_side_encryption_configuration.terraform_state: Creation complete after 0s [id=dataops-terraform-state]
aws_s3_bucket_versioning.terraform_state: Creation complete after 1s [id=dataops-terraform-state]
aws_dynamodb_table.terraform_locks: Creation complete after 7s [id=dataops-terraform-locks]

Apply complete! Resources: 5 added, 0 changed, 0 destroyed.

Outputs:

aws_region = "us-east-1"
terraform_locks_table_name = "dataops-terraform-locks"
terraform_state_bucket_arn = "arn:aws:s3:::dataops-terraform-state"
terraform_state_bucket_name = "dataops-terraform-state"

```

## 3. DEV - Init

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...

Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.

Initializing modules...
- network in ../../modules/network
- iam in ../../modules/iam

Initializing provider plugins...
- Reusing version 6.73.0 of hashicorp/aws from the dependency lock file
- Installing hashicorp/aws v6.73.0...
- Installed hashicorp/aws v6.73.0 (signed by HashiCorp)


Warning: Deprecated Parameter

  on localstack_providers_override.tf line 123, in terraform:
 123:     dynamodb_table = "dataops-terraform-locks"

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.

```

## 4. DEV - Validate

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...

Success! The configuration is valid.


```

## 5. DEV - Plan

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...


Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.iam.data.aws_iam_policy_document.etl_assume_role: Reading...
module.iam.data.aws_caller_identity.current: Reading...
module.iam.data.aws_iam_policy_document.etl_assume_role: Read complete after 0s [id=2690255455]
module.iam.data.aws_caller_identity.current: Read complete after 0s [id=000000000000]
module.iam.data.aws_iam_policy_document.audit_assume_role: Reading...
module.iam.data.aws_iam_policy_document.audit_assume_role: Read complete after 0s [id=2705921516]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create
 <= read (data resources)

Terraform will perform the following actions:

  # aws_s3_bucket.data will be created
  + resource "aws_s3_bucket" "data" {
      + acceleration_status         = (known after apply)
      + acl                         = (known after apply)
      + arn                         = (known after apply)
      + bucket                      = "dataops-dev-data"
      + bucket_domain_name          = (known after apply)
      + bucket_namespace            = (known after apply)
      + bucket_prefix               = (known after apply)
      + bucket_region               = (known after apply)
      + bucket_regional_domain_name = (known after apply)
      + force_destroy               = false
      + hosted_zone_id              = (known after apply)
      + id                          = (known after apply)
      + object_lock_enabled         = (known after apply)
      + policy                      = (known after apply)
      + region                      = "us-east-1"
      + request_payer               = (known after apply)
      + tags                        = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
          + "Purpose"     = "Streaming"
        }
      + tags_all                    = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "dataops-aws"
          + "Purpose"     = "Streaming"
        }
      + website_domain              = (known after apply)
      + website_endpoint            = (known after apply)

      + cors_rule (known after apply)

      + grant (known after apply)

      + lifecycle_rule (known after apply)

      + logging (known after apply)

      + object_lock_configuration (known after apply)

      + replication_configuration (known after apply)

      + server_side_encryption_configuration (known after apply)

      + versioning (known after apply)

      + website (known after apply)
    }

  # aws_s3_bucket_public_access_block.data will be created
  + resource "aws_s3_bucket_public_access_block" "data" {
      + block_public_acls       = true
      + block_public_policy     = true
      + bucket                  = (known after apply)
      + id                      = (known after apply)
      + ignore_public_acls      = true
      + region                  = "us-east-1"
      + restrict_public_buckets = true
    }

  # aws_s3_bucket_server_side_encryption_configuration.data will be created
  + resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + region = "us-east-1"

      + rule {
          + blocked_encryption_types = (known after apply)
          + bucket_key_enabled       = (known after apply)

          + apply_server_side_encryption_by_default {
              + kms_master_key_id = (known after apply)
              + sse_algorithm     = "AES256"
            }
        }
    }

  # aws_s3_bucket_versioning.data will be created
  + resource "aws_s3_bucket_versioning" "data" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + region = "us-east-1"

      + versioning_configuration {
          + mfa_delete = (known after apply)
          + status     = "Enabled"
        }
    }

  # module.iam.data.aws_iam_policy_document.audit_read will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "audit_read" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:GetObject",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "ReadDataObjects"
        }
      + statement {
          + actions   = [
              + "s3:ListBucket",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "ListDataPrefix"

          + condition {
              + test     = "StringLike"
              + values   = [
                  + "streaming/*",
                ]
              + variable = "s3:prefix"
            }
        }
      + statement {
          + actions   = [
              + "ec2:DescribeRouteTables",
              + "ec2:DescribeSubnets",
              + "ec2:DescribeVpcEndpoints",
              + "ec2:DescribeVpcs",
            ]
          + effect    = "Allow"
          + resources = [
              + "*",
            ]
          + sid       = "ReadNetworkConfiguration"
        }
    }

  # module.iam.data.aws_iam_policy_document.etl_s3 will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "etl_s3" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:GetObject",
              + "s3:PutObject",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "ReadWriteDataObjects"
        }
      + statement {
          + actions   = [
              + "s3:ListBucket",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "ListDataPrefix"

          + condition {
              + test     = "StringLike"
              + values   = [
                  + "streaming/*",
                ]
              + variable = "s3:prefix"
            }
        }
    }

  # module.iam.aws_iam_policy.audit_read will be created
  + resource "aws_iam_policy" "audit_read" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Politica de auditoria de solo lectura"
      + id               = (known after apply)
      + name             = "dataops-dev-audit-read"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = (known after apply)
      + policy_id        = (known after apply)
      + tags_all         = (known after apply)
    }

  # module.iam.aws_iam_policy.etl_s3 will be created
  + resource "aws_iam_policy" "etl_s3" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Lectura y escritura sobre el prefijo autorizado"
      + id               = (known after apply)
      + name             = "dataops-dev-etl-s3"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = (known after apply)
      + policy_id        = (known after apply)
      + tags_all         = (known after apply)
    }

  # module.iam.aws_iam_role.audit_role will be created
  + resource "aws_iam_role" "audit_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + AWS = "arn:aws:iam::000000000000:root"
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de auditoria de infraestructura"
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataops-dev-audit-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags_all              = (known after apply)
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.iam.aws_iam_role.etl_role will be created
  + resource "aws_iam_role" "etl_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = "lambda.amazonaws.com"
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de procesamiento de datos"
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataops-dev-etl-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags_all              = (known after apply)
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.iam.aws_iam_role_policy_attachment.audit_read will be created
  + resource "aws_iam_role_policy_attachment" "audit_read" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dataops-dev-audit-role"
    }

  # module.iam.aws_iam_role_policy_attachment.etl_s3 will be created
  + resource "aws_iam_role_policy_attachment" "etl_s3" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dataops-dev-etl-role"
    }

  # module.network.aws_route_table.private will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-rt"
          + "Project"     = "dataops-aws"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-rt"
          + "Project"     = "dataops-aws"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table_association.private_a will be created
  + resource "aws_route_table_association" "private_a" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_route_table_association.private_b will be created
  + resource "aws_route_table_association" "private_b" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_subnet.private_a will be created
  + resource "aws_subnet" "private_a" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-a"
          + "Project"     = "dataops-aws"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-a"
          + "Project"     = "dataops-aws"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_subnet.private_b will be created
  + resource "aws_subnet" "private_b" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.2.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-b"
          + "Project"     = "dataops-aws"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-private-b"
          + "Project"     = "dataops-aws"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_vpc.data_vpc will be created
  + resource "aws_vpc" "data_vpc" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.20.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + region                               = "us-east-1"
      + tags                                 = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-vpc"
          + "Project"     = "dataops-aws"
        }
      + tags_all                             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-vpc"
          + "Project"     = "dataops-aws"
        }
    }

  # module.network.aws_vpc_endpoint.s3 will be created
  + resource "aws_vpc_endpoint" "s3" {
      + arn                   = (known after apply)
      + cidr_blocks           = (known after apply)
      + dns_entry             = (known after apply)
      + id                    = (known after apply)
      + ip_address_type       = (known after apply)
      + network_interface_ids = (known after apply)
      + owner_id              = (known after apply)
      + policy                = (known after apply)
      + prefix_list_id        = (known after apply)
      + private_dns_enabled   = (known after apply)
      + region                = "us-east-1"
      + requester_managed     = (known after apply)
      + route_table_ids       = (known after apply)
      + security_group_ids    = (known after apply)
      + service_name          = "com.amazonaws.us-east-1.s3"
      + service_region        = (known after apply)
      + state                 = (known after apply)
      + subnet_ids            = (known after apply)
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-s3-endpoint"
          + "Project"     = "dataops-aws"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dataops-dev-s3-endpoint"
          + "Project"     = "dataops-aws"
        }
      + vpc_endpoint_type     = "Gateway"
      + vpc_id                = (known after apply)

      + dns_options (known after apply)

      + subnet_configuration (known after apply)
    }

Plan: 17 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + audit_policy_arn   = (known after apply)
  + audit_role_arn     = (known after apply)
  + data_bucket_name   = (known after apply)
  + etl_role_arn       = (known after apply)
  + etl_s3_policy_arn  = (known after apply)
  + private_subnet_ids = [
      + (known after apply),
      + (known after apply),
    ]
  + s3_vpc_endpoint_id = (known after apply)
  + vpc_id             = (known after apply)

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"

```

## 6. DEV - Apply

```text
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...


Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.iam.aws_iam_role.etl_role: Creating...
module.iam.aws_iam_role.audit_role: Creating...
module.network.aws_vpc.data_vpc: Creating...
aws_s3_bucket.data: Creating...
module.iam.aws_iam_role.audit_role: Creation complete after 0s [id=dataops-dev-audit-role]
module.iam.aws_iam_role.etl_role: Creation complete after 0s [id=dataops-dev-etl-role]
aws_s3_bucket.data: Creation complete after 1s [id=dataops-dev-data]
module.iam.data.aws_iam_policy_document.etl_s3: Reading...
module.iam.data.aws_iam_policy_document.audit_read: Reading...
aws_s3_bucket_versioning.data: Creating...
aws_s3_bucket_server_side_encryption_configuration.data: Creating...
aws_s3_bucket_public_access_block.data: Creating...
module.iam.data.aws_iam_policy_document.etl_s3: Read complete after 0s [id=563137541]
module.iam.data.aws_iam_policy_document.audit_read: Read complete after 0s [id=449464954]
module.iam.aws_iam_policy.etl_s3: Creating...
module.iam.aws_iam_policy.audit_read: Creating...
aws_s3_bucket_server_side_encryption_configuration.data: Creation complete after 0s [id=dataops-dev-data]
module.iam.aws_iam_policy.audit_read: Creation complete after 0s [id=arn:aws:iam::000000000000:policy/dataops-dev-audit-read]
module.iam.aws_iam_role_policy_attachment.audit_read: Creating...
aws_s3_bucket_public_access_block.data: Creation complete after 0s [id=dataops-dev-data]
module.iam.aws_iam_policy.etl_s3: Creation complete after 0s [id=arn:aws:iam::000000000000:policy/dataops-dev-etl-s3]
module.iam.aws_iam_role_policy_attachment.etl_s3: Creating...
module.iam.aws_iam_role_policy_attachment.audit_read: Creation complete after 0s [id=dataops-dev-audit-role/arn:aws:iam::000000000000:policy/dataops-dev-audit-read]
module.iam.aws_iam_role_policy_attachment.etl_s3: Creation complete after 0s [id=dataops-dev-etl-role/arn:aws:iam::000000000000:policy/dataops-dev-etl-s3]
module.network.aws_vpc.data_vpc: Creation complete after 1s [id=vpc-5e17d82ffec617b9a]
module.network.aws_subnet.private_b: Creating...
module.network.aws_route_table.private: Creating...
module.network.aws_subnet.private_a: Creating...
module.network.aws_subnet.private_b: Creation complete after 1s [id=subnet-f6a17a50940846882]
module.network.aws_subnet.private_a: Creation complete after 1s [id=subnet-b85a36cc14b92b541]
module.network.aws_route_table.private: Creation complete after 1s [id=rtb-c83036814322ab120]
module.network.aws_route_table_association.private_b: Creating...
module.network.aws_route_table_association.private_a: Creating...
module.network.aws_vpc_endpoint.s3: Creating...
module.network.aws_route_table_association.private_b: Creation complete after 0s [id=rtbassoc-9ee73c29918349f95]
module.network.aws_route_table_association.private_a: Creation complete after 0s [id=rtbassoc-a620131f7d7630dcd]
aws_s3_bucket_versioning.data: Creation complete after 1s [id=dataops-dev-data]
module.network.aws_vpc_endpoint.s3: Creation complete after 5s [id=vpce-c1245c70f46310869]

Apply complete! Resources: 17 added, 0 changed, 0 destroyed.

Outputs:

audit_policy_arn = "arn:aws:iam::000000000000:policy/dataops-dev-audit-read"
audit_role_arn = "arn:aws:iam::000000000000:role/dataops-dev-audit-role"
data_bucket_name = "dataops-dev-data"
etl_role_arn = "arn:aws:iam::000000000000:role/dataops-dev-etl-role"
etl_s3_policy_arn = "arn:aws:iam::000000000000:policy/dataops-dev-etl-s3"
private_subnet_ids = [
  "subnet-b85a36cc14b92b541",
  "subnet-f6a17a50940846882",
]
s3_vpc_endpoint_id = "vpce-c1245c70f46310869"
vpc_id = "vpc-5e17d82ffec617b9a"

```

## 7. Gateway Endpoint S3

```text
{
    "VpcEndpoints": [
        {
            "VpcEndpointId": "vpce-c1245c70f46310869",
            "VpcEndpointType": "Gateway",
            "VpcId": "vpc-5e17d82ffec617b9a",
            "ServiceName": "com.amazonaws.us-east-1.s3",
            "State": "available",
            "PolicyDocument": "{\"Statement\": [{\"Effect\": \"Allow\", \"Principal\": \"*\", \"Action\": \"*\", \"Resource\": \"*\"}]}",
            "RouteTableIds": [
                "rtb-c83036814322ab120"
            ],
            "SubnetIds": [],
            "Groups": [],
            "IpAddressType": "ipv4",
            "DnsOptions": {
                "DnsRecordIpType": "ipv4"
            },
            "PrivateDnsEnabled": false,
            "RequesterManaged": false,
            "NetworkInterfaceIds": [],
            "DnsEntries": [],
            "CreationTimestamp": "2026-11-28T15:05:53+00:00",
            "Tags": [
                {
                    "Key": "Name",
                    "Value": "dataops-dev-s3-endpoint"
                },
                {
                    "Key": "Project",
                    "Value": "dataops-aws"
                },
                {
                    "Key": "ManagedBy",
                    "Value": "Terraform"
                },
                {
                    "Key": "Environment",
                    "Value": "dev"
                }
            ],
            "OwnerId": "000000000000"
        }
    ]
}

```

## 8. Subredes privadas

```text
[
    {
        "ID": "subnet-b85a36cc14b92b541",
        "CIDR": "10.20.1.0/24",
        "AZ": "us-east-1a",
        "PublicIP": false
    },
    {
        "ID": "subnet-f6a17a50940846882",
        "CIDR": "10.20.2.0/24",
        "AZ": "us-east-1b",
        "PublicIP": false
    }
]

```

## 9. Tabla de rutas

```text
{
    "RouteTables": [
        {
            "Associations": [
                {
                    "Main": false,
                    "RouteTableAssociationId": "rtbassoc-a620131f7d7630dcd",
                    "RouteTableId": "rtb-c83036814322ab120",
                    "SubnetId": "subnet-b85a36cc14b92b541",
                    "AssociationState": {
                        "State": "associated"
                    }
                },
                {
                    "Main": false,
                    "RouteTableAssociationId": "rtbassoc-9ee73c29918349f95",
                    "RouteTableId": "rtb-c83036814322ab120",
                    "SubnetId": "subnet-f6a17a50940846882",
                    "AssociationState": {
                        "State": "associated"
                    }
                }
            ],
            "RouteTableId": "rtb-c83036814322ab120",
            "Routes": [
                {
                    "DestinationCidrBlock": "10.20.0.0/16",
                    "GatewayId": "local",
                    "Origin": "CreateRouteTable",
                    "State": "active"
                },
                {
                    "DestinationPrefixListId": "pl-0c7f8b62611e54f1d",
                    "GatewayId": "vpce-c1245c70f46310869",
                    "Origin": "CreateRoute",
                    "State": "active"
                }
            ],
            "Tags": [
                {
                    "Key": "ManagedBy",
                    "Value": "Terraform"
                },
                {
                    "Key": "Environment",
                    "Value": "dev"
                },
                {
                    "Key": "Project",
                    "Value": "dataops-aws"
                },
                {
                    "Key": "Name",
                    "Value": "dataops-dev-private-rt"
                }
            ],
            "VpcId": "vpc-5e17d82ffec617b9a",
            "OwnerId": "000000000000"
        }
    ]
}

```

## 10. Politica IAM ETL

```text
{
    "PolicyVersion": {
        "Document": {
            "Statement": [
                {
                    "Action": [
                        "s3:PutObject",
                        "s3:GetObject"
                    ],
                    "Effect": "Allow",
                    "Resource": "arn:aws:s3:::dataops-dev-data/streaming/*",
                    "Sid": "ReadWriteDataObjects"
                },
                {
                    "Action": "s3:ListBucket",
                    "Condition": {
                        "StringLike": {
                            "s3:prefix": "streaming/*"
                        }
                    },
                    "Effect": "Allow",
                    "Resource": "arn:aws:s3:::dataops-dev-data",
                    "Sid": "ListDataPrefix"
                }
            ],
            "Version": "2012-10-17"
        },
        "VersionId": "v1",
        "IsDefaultVersion": true,
        "CreateDate": "2026-11-28T15:05:52.571023+00:00"
    }
}

```

## 11. Politica IAM Auditor

```text
{
    "PolicyVersion": {
        "Document": {
            "Statement": [
                {
                    "Action": "s3:GetObject",
                    "Effect": "Allow",
                    "Resource": "arn:aws:s3:::dataops-dev-data/streaming/*",
                    "Sid": "ReadDataObjects"
                },
                {
                    "Action": "s3:ListBucket",
                    "Condition": {
                        "StringLike": {
                            "s3:prefix": "streaming/*"
                        }
                    },
                    "Effect": "Allow",
                    "Resource": "arn:aws:s3:::dataops-dev-data",
                    "Sid": "ListDataPrefix"
                },
                {
                    "Action": [
                        "ec2:DescribeVpcs",
                        "ec2:DescribeVpcEndpoints",
                        "ec2:DescribeSubnets",
                        "ec2:DescribeRouteTables"
                    ],
                    "Effect": "Allow",
                    "Resource": "*",
                    "Sid": "ReadNetworkConfiguration"
                }
            ],
            "Version": "2012-10-17"
        },
        "VersionId": "v1",
        "IsDefaultVersion": true,
        "CreateDate": "2026-11-28T15:05:52.580262+00:00"
    }
}

```

## 12. Estado remoto S3

```text
2026-11-28 15:05:58      41214 environments/dev/terraform.tfstate

```

## 13. DynamoDB

```text
{
    "Items": [
        {
            "Digest": {
                "S": "3809e9e3d347a1a7c563237e74e52c40"
            },
            "LockID": {
                "S": "dataops-terraform-state/environments/dev/terraform.tfstate-md5"
            }
        }
    ],
    "Count": 1,
    "ScannedCount": 1,
    "ConsumedCapacity": null
}

```

## 14. Observaciones tecnicas

- Se utiliza tflocal por requerimiento de la consigna.
- Se mantiene DynamoDB como mecanismo de state locking.
- Ambas herramientas o configuraciones presentan advertencias de deprecacion que no impidieron el despliegue.
- El registro MD5 de DynamoDB confirma el registro de integridad del estado remoto.
- Se verificaron las politicas IAM desplegadas.
- Las verificaciones corresponden a un entorno emulado y no a infraestructura AWS real.
- LocalStack no tiene persistencia configurada.
