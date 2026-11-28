terraform {
  backend "s3" {
    bucket         = "dataops-terraform-state"
    key            = "environments/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "dataops-terraform-locks"
    encrypt        = true
  }
}
