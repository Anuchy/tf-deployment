# DEFAULT PROVIDER REGION
aws_region = "ap-southeast-1"

###################################################################################################
# S3 BUCKETS - naya bucket / naya region add karna ho to bas ek aur block add karo.
# Jo feature use nahi karna: string ho to "" , list ho to [] , toggle ho to false.
###################################################################################################
buckets = {
  # Key (backup-src) = logical naam, tfvars me unique hona chahiye
  backup-src = {
    region        = "ap-southeast-1"
    name          = "backup-bucket01" # Globally unique naam (small letters, numbers, hyphen)
    unique_suffix = true              # true = naam ke aage random suffix lagega
    force_destroy = false             # true = objects hone par bhi destroy ho jayega
    acl           = ""                # "" = ACL disabled (recommended) | private | public-read | ...
    versioning    = false             # true = Enabled | false = Suspended

    # Public access block (true = block)
    # Website ke liye bucket policy kholni padti hai
    public_access = {
      block_acls       = true
      block_policy     = false # public read policy ke liye false and true ke case me policy = "" rakho
      ignore_acls      = true
      restrict_buckets = false # public read policy ke liye false and true ke case me policy = "" rakho
    }

    # Encryption
    encryption = {
      enabled    = true
      type       = "SSE-S3" # SSE-S3 | SSE-KMS
      kms_key_id = ""       # Sirf SSE-KMS ke liye. "" = AWS managed key
    }

    # Lifecycle - enabled = false to rules apply nahi honge (rules likhe rah sakte hain)
    # Rule example (bucket-wide = prefix "", folder = "logs/", file = "a/b.txt"):
    #   { id = "bucket-wide", prefix = "", transition_days = 30, storage_class = "GLACIER", expire_days = 365 }
    # Optional per rule: enabled (true), noncurrent_expire_days (0=off), abort_multipart_days (7, 0=off)
    # storage_class: STANDARD_IA | ONEZONE_IA | INTELLIGENT_TIERING | GLACIER_IR | GLACIER | DEEP_ARCHIVE
    lifecycle = {
      enabled = false
      rules = [
        {
          # Pure bucket par: 30 din baad STANDARD_IA, 365 din baad delete
          id                     = "bucket-wide"
          prefix                 = ""
          transition_days        = 30
          storage_class          = "STANDARD_IA"
          expire_days            = 365
          noncurrent_expire_days = 60 # purane versions 60 din baad delete
          abort_multipart_days   = 7
        },
        {
          # Sirf logs/ folder: 90 din baad delete
          id          = "logs-folder"
          prefix      = "logs/"
          expire_days = 90
        },
        {
          # Sirf ek file: 30 din baad delete
          id          = "temp-file"
          prefix      = "tmp/export.csv"
          expire_days = 30
        }
      ]
    }

    # CORS - enabled = false to CORS apply nahi hoga. Rule example:
    #   { methods = ["GET", "PUT"], origins = ["https://example.com"] }
    # Optional per rule: headers (["*"]), expose ([]), max_age (3000)
    cors = {
      enabled = false
      rules = [
        {
          # Website se files read karne ke liye
          methods = ["GET", "HEAD"]
          origins = ["https://www.example.com", "https://app.example.com"]
          headers = ["*"]
          expose  = ["ETag"]
          max_age = 3000
        },
        {
          # Upload ke liye (sirf admin domain)
          methods = ["PUT", "POST"]
          origins = ["https://admin.example.com"]
          headers = ["Content-Type", "Authorization"]
        }
      ]
    }

    # Bucket policy JSON - "" = none. Policy me __BUCKET_ARN__ likhoge to asli ARN lag jayega.
    # Example:
    #   policy = <<-EOT
    #     {"Version":"2012-10-17","Statement":[{"Effect":"Deny","Principal":"*","Action":"s3:*",
    #     "Resource":["__BUCKET_ARN__","__BUCKET_ARN__/*"],"Condition":{"Bool":{"aws:SecureTransport":"false"}}}]}
    #   EOT
    # policy = ""     # For Empty policy
    policy = <<-EOT
      {
        "Version": "2012-10-17",
        "Statement": [
          {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "__BUCKET_ARN__/*"
          }
        ]
      }
    EOT

    # Access logging - target = isi file ke dusre bucket ka key YA existing bucket ka naam (same region)
    logging = {
      enabled = false
      target  = "access-logs"
      prefix  = "app-assets/" # "" = bucket ke naam ka folder
    }

    # Static website hosting (public access block alag se kholna padega)
    website = {
      enabled = false
      index   = "index.html"
      error   = "error.html" # "" = no error page
    }

    # Replication (source aur destination dono me versioning = true zaroori)
    replication = {
      enabled         = false
      dest_key        = ""         # Same-account: isi file ke dusre bucket ka key (e.g. "backup-dst")
      dest_arn        = ""         # Ya external bucket ARN (cross-account). dest_key aur dest_arn me se sirf ek
      dest_account_id = ""         # Sirf cross-account me 12-digit account ID, warna ""
      storage_class   = "STANDARD" # STANDARD | STANDARD_IA | GLACIER | DEEP_ARCHIVE ...
    }

    # Mandatory tags
    tags = {
      Name          = "backup-bucket01"
      name          = "backup-bucket01"
      project       = "s3-management"
      business_unit = "IT Infrastructure"
      environment   = "production"
      owner         = "devops-team"
      application   = "backup"
      description   = "Backup source bucket"
    }

    # Extra tags (optional)
    extra_tags = {
      CostCenter = ""
      Backup     = ""
    }
  }

  # EXAMPLE: dusre region me destination bucket or next Bucket ke liye (uncomment karke use karo).
  # Phir backup-src me replication = { enabled = true, dest_key = "backup-dst", ... } kar do.
  # backup-dst = {
  #   region        = "ap-southeast-1"
  #   name          = "backup-bucket01-dr"
  #   unique_suffix = true
  #   force_destroy = false
  #   acl           = ""
  #   versioning    = true # replication ke liye true zaroori
  #
  #   public_access = { block_acls = true, block_policy = true, ignore_acls = true, restrict_buckets = true }
  #   encryption    = { enabled = true, type = "SSE-S3", kms_key_id = "" }
  #   lifecycle     = { enabled = false, rules = [] }
  #   cors          = { enabled = false, rules = [] }
  #   policy        = ""
  #   logging       = { enabled = false, target = "", prefix = "" }
  #   website       = { enabled = false, index = "index.html", error = "" }
  #   replication   = { enabled = false, dest_key = "", dest_arn = "", dest_account_id = "", storage_class = "STANDARD" }
  #
  #   tags = {
  #     Name          = "backup-bucket01-dr"
  #     name          = "backup-bucket01-dr"
  #     project       = "s3-management"
  #     business_unit = "IT Infrastructure"
  #     environment   = "production"
  #     owner         = "devops-team"
  #     application   = "backup"
  #     description   = "Backup destination bucket (DR region)"
  #   }
  #   extra_tags = { Purpose = "Backup" }
  # }
}
