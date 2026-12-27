terraform {
  backend "s3" {
    bucket       = "oventiq-tf-pipeline-artifacts-2026"
    key          = "terraform-state/centralised/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
