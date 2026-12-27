
# ============================================================
# GLOBAL AWS CONFIGURATION
# ============================================================

aws_region = "ap-southeast-1"


# ============================================================
# S3 BUCKET CONFIGURATION
# ============================================================

buckets = {
  backup-src = {
    region        = "ap-southeast-1"
    bucket_name   = "backup-bucket01"
    unique_suffix = true
    force_destroy = false
    acl           = ""

    versioning = {
      enabled = false
    }

    public_access = {
      block_acls       = true
      block_policy     = false
      ignore_acls      = true
      restrict_buckets = false
    }

    encryption = {
      enabled = true
      type    = "SSE-S3"
    }

    lifecycle = {
      enabled = false

      rules = [
        {
          id      = "bucket-wide"
          enabled = true
          prefix  = ""

          transitions = [
            {
              days          = 30
              storage_class = "STANDARD_IA"
            }
          ]

          expiration_days         = 365
          noncurrent_expiration   = 60
          abort_incomplete_upload = 7
        },
        {
          id              = "logs-expiration"
          enabled         = true
          prefix          = "logs/"
          expiration_days = 90
        },
        {
          id              = "temp-expiration"
          enabled         = true
          prefix          = "temp/"
          expiration_days = 30
        }
      ]
    }

    cors = {
      enabled = false

      rules = [
        {
          allowed_headers = ["*"]
          allowed_methods = ["GET", "PUT", "POST"]
          allowed_origins = ["*"]
          expose_headers  = ["ETag"]
          max_age_seconds = 3000
        },
        {
          allowed_headers = ["*"]
          allowed_methods = ["GET", "HEAD"]
          allowed_origins = ["*"]
          expose_headers  = []
          max_age_seconds = 3000
        }
      ]
    }

    bucket_policy = {
      enabled = true

      statements = [
        {
          sid       = "PublicReadGetObject"
          effect    = "Allow"
          actions   = ["s3:GetObject"]
          resources = ["__BUCKET_ARN__/*"]

          principals = {
            type        = "*"
            identifiers = ["*"]
          }
        }
      ]
    }

    logging = {
      enabled       = false
      target_bucket = "access-logs"
      target_prefix = "app-assets/"
    }

    website = {
      enabled        = false
      index_document = "index.html"
      error_document = "error.html"
    }

    replication = {
      enabled            = false
      destination_bucket = ""
      storage_class      = "STANDARD"
    }

    tags = {
      Name          = "backup-bucket01"
      name          = "backup-bucket01"
      project       = "s3-management"
      business_unit = "IT Infrastructure"
      environment   = "production"
      owner          = "devops-team"
      application    = "backup"
      description    = "Backup source bucket"
    }

    extra_tags = {
      CostCenter = ""
      Backup     = ""
    }
  }
}


# ============================================================
# EC2 GLOBAL CONFIGURATION
# ============================================================

default_region      = "ap-southeast-1"
default_volume_type = "gp3"


# ============================================================
# EC2 INSTANCES CONFIGURATION
# ============================================================

ec2_instances = {

  # ----------------------------------------------------------
  # 1. DISCOVERY SERVER
  # ----------------------------------------------------------

  sbi-syd-discover-01 = {
    region              = ""
    key_name            = ""
    ami_id              = "ami-0edd0480cb423ddb7"
    instance_type       = "t3.micro"
    os_type             = "linux"
    vpc_id              = ""
    subnet              = "SBI_Public_Subnet-1"
    security_groups     = ["sbi-sg-discovery"]
    userdata_file       = ""
    deletion_protection = false
    enable_eip          = true
    ebs_encryption      = false
    root_volume_size    = null
    root_volume_type    = null
    data_volumes        = []

    tags = {
      Name          = "sbi-syd-discover-01"
      project       = "sbi-migration"
      business_unit = "IT Infrastructure"
      environment   = "lab"
      owner         = "dibyas"
      application   = "Discovery"
      description   = "Migration discovery server"
    }
  }

  # ----------------------------------------------------------
  # 2. LINUX APPLICATION SERVER
  # ----------------------------------------------------------

  sbi-syd-app-lnx-01 = {
    region              = ""
    key_name            = ""
    ami_id              = "ami-051e7e5ff9c53105f"
    instance_type       = "t3.micro"
    os_type             = "linux"
    vpc_id              = ""
    subnet              = "SBI_Private_Subnet-1"
    security_groups     = ["sbi-sg-linux-app"]
    userdata_file       = "linux-volumes.sh"
    deletion_protection = false
    enable_eip          = false
    ebs_encryption      = true
    root_volume_size    = 10
    root_volume_type    = null

    data_volumes = [
      {
        size   = 100
        device = "xvdb"
      },
      {
        size   = 200
        device = "xvdc"
      }
    ]

    tags = {
      Name          = "sbi-syd-app-lnx-01"
      project       = "sbi-migration"
      business_unit = "IT Infrastructure"
      environment   = "lab"
      owner         = "dibyas"
      application   = "Application"
      description   = "Linux application server"
    }
  }

  # ----------------------------------------------------------
  # 3. WINDOWS DOMAIN CONTROLLER
  # ----------------------------------------------------------

  sbi-syd-dc-win-01 = {
    region              = ""
    key_name            = ""
    ami_id              = "ami-069985c94bc5e776f"
    instance_type       = "t3.micro"
    os_type             = "windows"
    vpc_id              = ""
    subnet              = "SBI_Private_Subnet-3"
    security_groups     = ["sbi-sg-windows"]
    userdata_file       = ""
    deletion_protection = false
    enable_eip          = false
    ebs_encryption      = false
    root_volume_size    = null
    root_volume_type    = null
    data_volumes        = []

    tags = {
      Name          = "sbi-syd-dc-win-01"
      project       = "sbi-migration"
      business_unit = "IT Infrastructure"
      environment   = "lab"
      owner         = "dibyas"
      application   = "Domain Controller"
      description   = "Windows domain controller"
    }
  }

  # ----------------------------------------------------------
  # 4. WINDOWS TREASURY SERVER
  # ----------------------------------------------------------

  sbi-syd-trs-win-02 = {
    region              = ""
    key_name            = ""
    ami_id              = "ami-069985c94bc5e776f"
    instance_type       = "t3.micro"
    os_type             = "windows"
    vpc_id              = ""
    subnet              = "SBI_Private_Subnet-3"
    security_groups     = ["sbi-sg-windows"]
    userdata_file       = "windows-volumes.ps1"
    deletion_protection = false
    enable_eip          = false
    ebs_encryption      = true
    root_volume_size    = 40
    root_volume_type    = null

    data_volumes = [
      {
        size   = 50
        device = "xvdg"
      },
      {
        size       = 60
        device     = "xvdh"
        throughput = 250
      }
    ]

    tags = {
      Name          = "sbi-syd-trs-win-02"
      project       = "sbi-migration"
      business_unit = "IT Infrastructure"
      environment   = "lab"
      owner         = "dibyas"
      application   = "Treasury"
      description   = "Windows treasury server"
    }
  }
}
