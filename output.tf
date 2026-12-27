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
#  OUTPUTS
############################################################################

output "instance_ids" {
  description = "ec2 instance IDs"
  value       = module.ec2_instances.instance_ids
}

output "instance_public_ips" {
  description = "ec2 public IP addresses"
  value       = module.ec2_instances.instance_public_ips
}

output "instance_eips" {
  description = "Elastic IP addresses"
  value       = module.ec2_instances.instance_eips
}

output "instance_private_ips" {
  description = "ec2 private IP addresses"
  value       = module.ec2_instances.instance_private_ips
}

output "instance_regions" {
  description = "Region of each ec2 instance"
  value       = module.ec2_instances.instance_regions
}

output "iam_role_names" {
  description = "IAM role names created for ec2"
  value       = module.ec2_instances.iam_role_names
}

output "windows_password" {
  description = "Windows Administrator passwords"
  value       = module.ec2_instances.windows_password
  sensitive   = true
}

output "data_volume_ids" {
  description = "EBS data volume IDs"
  value       = module.ec2_instances.data_volume_ids
}

output "instance_network" {
  description = "VPC and subnet details for each ec2 instance"
  value       = module.ec2_instances.instance_network
}
