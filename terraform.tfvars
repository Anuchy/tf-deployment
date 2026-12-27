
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
    name          = "backup-bucket01"
    unique_suffix = true
    force_destroy = false
    acl           = ""
    versioning    = false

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
          id                     = "bucket-wide"
          enabled                = true
          prefix                 = ""
          transition_days        = 30
          storage_class          = "STANDARD_IA"
          expire_days            = 365
          noncurrent_expire_days = 60
          abort_multipart_days   = 7
        },
        {
          id                     = "logs-expiration"
          enabled                = true
          prefix                 = "logs/"
          transition_days        = 0
          storage_class          = ""
          expire_days            = 90
          noncurrent_expire_days = 0
          abort_multipart_days   = 7
        },
        {
          id                     = "temp-expiration"
          enabled                = true
          prefix                 = "temp/"
          transition_days        = 0
          storage_class          = ""
          expire_days            = 30
          noncurrent_expire_days = 0
          abort_multipart_days   = 7
        }
      ]
    }

    cors = {
      enabled = false

      rules = [
        {
          methods = ["GET", "PUT", "POST"]
          origins = ["*"]
          headers = ["*"]
          expose  = ["ETag"]
          max_age = 3000
        },
        {
          methods = ["GET", "HEAD"]
          origins = ["*"]
          headers = ["*"]
          expose  = []
          max_age = 3000
        }
      ]
    }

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

    logging = {
      enabled = false
      target  = "access-logs"
      prefix  = "app-assets/"
    }

    website = {
      enabled = false
      index   = "index.html"
      error   = "error.html"
    }

    replication = {
      enabled         = false
      dest_key        = ""
      dest_arn        = ""
      dest_account_id = ""
      storage_class   = "STANDARD"
    }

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
    ami_id              = "ami-06244bfa503d00e42"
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
      name          = "sbi-syd-discover-01"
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
    ami_id              = "ami-06244bfa503d00e42"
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
      name          = "sbi-syd-discover-01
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
    ami_id              = "ami-08bcd569e6d601429"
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
      name          = "sbi-syd-discover-01"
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
    ami_id              = "ami-08bcd569e6d601429"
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
      name          = "sbi-syd-discover-01"
      project       = "sbi-migration"
      business_unit = "IT Infrastructure"
      environment   = "lab"
      owner         = "dibyas"
      application   = "Treasury"
      description   = "Windows treasury server"
    }
  }
}
