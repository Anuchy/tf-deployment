# Sab outputs "bucket-key => value" map hain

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