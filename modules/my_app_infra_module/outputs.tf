output "instance_public_ip" {
  value = aws_instance.app_server.public_ip
}

output "instance_id" {
  value = aws_instance.app_server.id
}

output "s3_bucket_name" {
  value = aws_s3_bucket.app_bucket.bucket
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.app_table.name
}