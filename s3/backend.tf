terraform {
  backend "s3" {
    bucket = "aws-rds-lab-uat-tfstate-379995599860"
    key    = "s3/terraform.tfstate"
    region = "ap-southeast-2"
  }
}