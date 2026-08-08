terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project = "s3-labs-lab-05"
      ManagedBy = "Terraform"
      Owner = "Emmanuel Mulenga"
      Lab = "S3-Permissions-Explicit-Deny"
      Series = "S3-Labs"
    }
  }
}
