output "bucket_name" { value = aws_s3_bucket.lab.id }
output "presigned_url" { value = data.external.presigned_url.result.url }
output "presigned_url_expiry_seconds" { value = "3600" }
