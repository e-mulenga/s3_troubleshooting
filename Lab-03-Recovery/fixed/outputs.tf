output "bucket_name" { value = aws_s3_bucket.lab.id }
output "bucket_url" {
  value = "https://${aws_s3_bucket.lab.id}.s3.${var.aws_region}.amazonaws.com/index.html"
}
output "list_versions_command" {
  value = "aws s3api list-object-versions --bucket ${aws_s3_bucket.lab.id} --prefix index.html"
}
