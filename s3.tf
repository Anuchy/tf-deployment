module "S3_Bucket" {
  source = "git::https://github.com/Anuchy/tf-modules.git//modules/S3_BUCKET?ref=main"
  #

  buckets = var.buckets
}
