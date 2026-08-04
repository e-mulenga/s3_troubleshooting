variable "aws_region" {
  description = "The region assumed by the application / URL-building code"
  type        = string
  default     = "us-east-1"
}

variable "actual_bucket_region" {
  description = "The region where the S3 bucket is actually created"
  type        = string
  default     = "eu-west-1"
}
