output "dev_server_ip" {
  value = module.dev_infra.instance_public_ip
}

output "dev_bucket_name" {
  value = module.dev_infra.s3_bucket_name
}

output "dev_table_name" {
  value = module.dev_infra.dynamodb_table_name
}