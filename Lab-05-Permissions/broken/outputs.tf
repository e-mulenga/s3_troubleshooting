output "bucket_name" { value = aws_s3_bucket.lab.id }
output "bucket_url" {
  value = "https://${aws_s3_bucket.lab.id}.s3.${var.aws_region}.amazonaws.com/index.html"
}
output "diagnosis_command" {
  value = "aws s3api get-bucket-policy --bucket ${aws_s3_bucket.lab.id} --query Policy --output text | jq ."
}
