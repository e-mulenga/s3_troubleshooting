output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.lab.id
}

output "bucket_actual_region" {
  description = "The region the bucket was actually created in"
  value       = var.actual_bucket_region
}

output "bucket_url" {
  description = "URL built using the WRONG (app default) region — this is the bug"
  value       = "https://${aws_s3_bucket.lab.id}.s3.${var.aws_region}.amazonaws.com/index.html"
}

output "correct_bucket_url" {
  description = "What the URL SHOULD be, using the bucket's real region"
  value       = "https://${aws_s3_bucket.lab.id}.s3.${var.actual_bucket_region}.amazonaws.com/index.html"
}

output "diagnosis_command" {
  description = "Ask AWS directly which region the bucket lives in"
  value       = "aws s3api get-bucket-location --bucket ${aws_s3_bucket.lab.id}"
}
