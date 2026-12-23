# Default region. Har bucket apna `region` tfvars se leta hai,
# isliye alag provider alias (primary/secondary) ki ab zaroorat nahi.
provider "aws" {
  region = var.aws_region
  # profile = "profile_name"
}
