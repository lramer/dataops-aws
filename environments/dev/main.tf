
provider "aws" {
  region = "us-east-2"
}

module "network" {
  source = "../../modules/network"
}

module "iam" {
  source = "../../modules/iam"

  data_bucket_name = var.data_bucket_name
}
