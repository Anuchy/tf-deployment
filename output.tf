############################################################################
# S3 OUTPUTS
############################################################################

output "bucket_names" {
  description = "Created bucket names"
  value       = module.S3_Bucket.bucket_names
}

output "bucket_arns" {
  description = "Bucket ARNs"
  value       = module.S3_Bucket.bucket_arns
}

output "bucket_regions" {
  description = "Bucket regions"
  value       = module.S3_Bucket.bucket_regions
}

output "versioning_status" {
  description = "Versioning status of each bucket"
  value       = module.S3_Bucket.versioning_status
}

output "lifecycle_ids" {
  description = "Lifecycle configuration IDs"
  value       = module.S3_Bucket.lifecycle_ids
}

output "website_endpoints" {
  description = "Website endpoints (if website enabled)"
  value       = module.S3_Bucket.website_endpoints
}

output "replication_role_arns" {
  description = "IAM role ARNs for replication"
  value       = module.S3_Bucket.replication_role_arns
}

output "replication_policy_arns" {
  description = "IAM policy ARNs for replication"
  value       = module.S3_Bucket.replication_policy_arns
}

output "replication_configuration_ids" {
  description = "Replication configuration IDs"
  value       = module.S3_Bucket.replication_configuration_ids
}


############################################################################
# EC2 OUTPUTS
############################################################################

output "instance_ids" {
  description = "EC2 instance IDs"
  value       = module.EC2.instance_ids
}

output "instance_public_ips" {
  description = "EC2 public IP addresses"
  value       = module.EC2.instance_public_ips
}

output "instance_eips" {
  description = "Elastic IP addresses"
  value       = module.EC2.instance_eips
}

output "instance_private_ips" {
  description = "EC2 private IP addresses"
  value       = module.EC2.instance_private_ips
}

output "instance_regions" {
  description = "Region of each EC2 instance"
  value       = module.EC2.instance_regions
}

output "iam_role_names" {
  description = "IAM role names created for EC2"
  value       = module.EC2.iam_role_names
}

output "windows_password" {
  description = "Windows Administrator passwords"
  value       = module.EC2.windows_password
  sensitive   = true
}

output "data_volume_ids" {
  description = "EBS data volume IDs"
  value       = module.EC2.data_volume_ids
}

output "instance_network" {
  description = "VPC and subnet details for each EC2 instance"
  value       = module.EC2.instance_network
}
