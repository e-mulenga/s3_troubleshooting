terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Default provider — represents the "app" or "pipeline default" region
provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project   = "s3-labs-lab-02"
      ManagedBy = "Terraform"
      Owner     = "Emmanuel Mulenga"
      Lab       = "S3-Bucket-Region"
      Series    = "S3-Labs"
    }
  }
}

# Aliased provider — represents where the bucket is ACTUALLY created
provider "aws" {
  alias  = "bucket_region"
  region = var.actual_bucket_region
  default_tags {
    tags = {
      Project   = "s3-labs-lab-02"
      ManagedBy = "Terraform"
      Owner     = "Emmanuel Mulenga"
      Lab       = "S3-Bucket-Region"
      Series    = "S3-Labs"
    }
  }
}
