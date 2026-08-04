output "source_bucket_name"      { value = aws_s3_bucket.source.id }
output "destination_bucket_name" { value = aws_s3_bucket.destination.id }
output "list_source_command" {
  value = "aws s3 ls s3://${aws_s3_bucket.source.id}/ --recursive"
}
output "list_destination_command" {
  value = "aws s3 ls s3://${aws_s3_bucket.destination.id}/ --recursive"
}
output "replication_status_command" {
  value = "aws s3api get-bucket-replication --bucket ${aws_s3_bucket.source.id}"
}
