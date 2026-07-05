terraform {
  backend "s3" {
    bucket       = "kerberos-terraform-state-476889837791"
    key          = "workloads/kerberos-main/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true

    assume_role = {
      role_arn = "arn:aws:iam::476889837791:role/TerraformStateAccess"
    }
  }
}

provider "aws" {
  region = "eu-north-1"

  assume_role {
    role_arn = "arn:aws:iam::985823270467:role/TerraformExecutionRole"
  }

  default_tags {
    tags = {
      ManagedBy   = "Terraform"
      Project     = "Kerberos"
      Environment = var.environment
    }
  }
}
