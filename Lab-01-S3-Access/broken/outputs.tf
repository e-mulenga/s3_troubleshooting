output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.lab.id
}

output "bucket_url" {
  description = "Regional S3 URL for testing public access"
  value       = "https://${aws_s3_bucket.lab.id}.s3.${var.aws_region}.amazonaws.com/index.html"
}

output "diagnosis_command" {
  description = "Check the bucket's current public access block settings"
  value       = "aws s3api get-public-access-block --bucket ${aws_s3_bucket.lab.id}"
}

output "diagnosis_policy_command" {
  description = "Check whether a bucket policy still exists"
  value       = "aws s3api get-bucket-policy --bucket ${aws_s3_bucket.lab.id}"
}
