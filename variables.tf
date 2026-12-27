
# ============================================================
# DEFAULT PROVIDER REGION
# ============================================================

variable "aws_region" {
  description = "Default AWS region for the provider"
  type        = string
}


# ============================================================
# S3 BUCKETS
# ============================================================

variable "buckets" {
  description = "Map of S3 buckets to create (map key = logical bucket name). Har bucket apne region me banega."

  type = map(object({
    region        = string
    name          = string
    unique_suffix = optional(bool, true)
    force_destroy = optional(bool, false)
    acl           = optional(string, "")
    versioning    = optional(bool, true)

    public_access = optional(object({
      block_acls       = optional(bool, true)
      block_policy     = optional(bool, true)
      ignore_acls      = optional(bool, true)
      restrict_buckets = optional(bool, true)
    }), {})

    encryption = optional(object({
      enabled    = optional(bool, true)
      type       = optional(string, "SSE-S3")
      kms_key_id = optional(string, "")
    }), {})

    lifecycle = optional(object({
      enabled = optional(bool, false)

      rules = optional(list(object({
        id                     = string
        enabled                = optional(bool, true)
        prefix                 = optional(string, "")
        transition_days        = optional(number, 0)
        storage_class          = optional(string, "")
        expire_days            = optional(number, 0)
        noncurrent_expire_days = optional(number, 0)
        abort_multipart_days   = optional(number, 7)
      })), [])
    }), {})

    cors = optional(object({
      enabled = optional(bool, false)

      rules = optional(list(object({
        methods = list(string)
        origins = list(string)
        headers = optional(list(string), ["*"])
        expose  = optional(list(string), [])
        max_age = optional(number, 3000)
      })), [])
    }), {})

    policy = optional(string, "")

    logging = optional(object({
      enabled = optional(bool, false)
      target  = optional(string, "")
      prefix  = optional(string, "")
    }), {})

    website = optional(object({
      enabled = optional(bool, false)
      index   = optional(string, "index.html")
      error   = optional(string, "")
    }), {})

    replication = optional(object({
      enabled         = optional(bool, false)
      dest_key        = optional(string, "")
      dest_arn        = optional(string, "")
      dest_account_id = optional(string, "")
      storage_class   = optional(string, "STANDARD")
    }), {})

    tags = object({
      Name          = string
      name          = string
      project       = string
      business_unit = string
      environment   = string
      owner         = string
      application   = string
      description   = string
    })

    extra_tags = optional(map(string), {})
  }))

  # ----------------------------------------------------------
  # S3 REGION VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", v.region))
    ])

    error_message = "region must be a valid AWS region such as ap-southeast-2."
  }

  # ----------------------------------------------------------
  # BUCKET NAME VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", v.name)) &&
      length(v.name) + (v.unique_suffix ? 9 : 0) >= 3 &&
      length(v.name) + (v.unique_suffix ? 9 : 0) <= 63
    ])

    error_message = "Invalid bucket name or total length."
  }

  # ----------------------------------------------------------
  # ACL VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      contains(
        [
          "",
          "private",
          "public-read",
          "public-read-write",
          "authenticated-read",
          "log-delivery-write"
        ],
        v.acl
      )
    ])

    error_message = "Invalid S3 ACL."
  }

  # ----------------------------------------------------------
  # ENCRYPTION VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      contains(["SSE-S3", "SSE-KMS"], v.encryption.type)
    ])

    error_message = "encryption.type must be SSE-S3 or SSE-KMS."
  }

  # ----------------------------------------------------------
  # LIFECYCLE STORAGE CLASS VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue(flatten([
      for k, v in var.buckets : [
        for r in v.lifecycle.rules :
        contains(
          [
            "",
            "STANDARD_IA",
            "ONEZONE_IA",
            "INTELLIGENT_TIERING",
            "GLACIER_IR",
            "GLACIER",
            "DEEP_ARCHIVE"
          ],
          r.storage_class
        )
      ]
    ]))

    error_message = "Invalid lifecycle storage class."
  }

  # ----------------------------------------------------------
  # LIFECYCLE VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      !v.lifecycle.enabled || length(v.lifecycle.rules) > 0
    ])

    error_message = "lifecycle.enabled = true requires at least one lifecycle rule."
  }

  # ----------------------------------------------------------
  # CORS VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      !v.cors.enabled || length(v.cors.rules) > 0
    ])

    error_message = "cors.enabled = true requires at least one CORS rule."
  }

  # ----------------------------------------------------------
  # BUCKET POLICY VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      v.policy == "" || can(jsondecode(v.policy))
    ])

    error_message = "policy must be empty or valid JSON."
  }

  # ----------------------------------------------------------
  # LOGGING VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      !v.logging.enabled || v.logging.target != ""
    ])

    error_message = "logging.enabled = true requires logging.target."
  }

  # ----------------------------------------------------------
  # WEBSITE VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      !v.website.enabled || v.website.index != ""
    ])

    error_message = "website.enabled = true requires website.index."
  }

  # ----------------------------------------------------------
  # REPLICATION ACCOUNT VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      v.replication.dest_account_id == "" ||
      can(regex("^[0-9]{12}$", v.replication.dest_account_id))
    ])

    error_message = "replication.dest_account_id must be empty or exactly 12 digits."
  }

  # ----------------------------------------------------------
  # REPLICATION STORAGE CLASS VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      contains(
        [
          "STANDARD",
          "STANDARD_IA",
          "ONEZONE_IA",
          "INTELLIGENT_TIERING",
          "GLACIER_IR",
          "GLACIER",
          "DEEP_ARCHIVE"
        ],
        v.replication.storage_class
      )
    ])

    error_message = "Invalid replication storage class."
  }

  # ----------------------------------------------------------
  # REPLICATION CONFIGURATION VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.buckets :
      !v.replication.enabled || (
        v.versioning &&
        (
          v.replication.dest_key != "" ?
          (
            v.replication.dest_arn == "" &&
            v.replication.dest_key != k &&
            try(var.buckets[v.replication.dest_key].versioning, false)
          ) :
          v.replication.dest_arn != ""
        )
      )
    ])

    error_message = "Replication requires versioning and exactly one valid destination."
  }
}


# ============================================================
# EC2 DEFAULT REGION
# ============================================================

variable "default_region" {
  description = "Default region when EC2 instance region is blank"
  type        = string
}


# ============================================================
# EC2 INSTANCES
# ============================================================

variable "ec2_instances" {
  description = "EC2 instances. Map key = instance name"

  type = map(object({
    region          = optional(string, "")
    key_name        = optional(string, "")
    ami_id          = string
    instance_type   = string
    os_type         = string
    subnet          = optional(string, "")
    vpc_id          = optional(string, "")
    security_groups = list(string)
    userdata_file   = optional(string, null)

    deletion_protection    = optional(bool, false)
    enable_eip             = optional(bool, false)
    ebs_encryption         = optional(bool, true)
    additional_policy_arns = optional(list(string), [])

    root_volume_size = optional(string)
    root_volume_type = optional(string)

    data_volumes = optional(list(object({
      size       = optional(string)
      device     = optional(string)
      type       = optional(string)
      iops       = optional(string)
      throughput = optional(string)
    })), [])

    tags = object({
      Name          = string
      name          = string
      project       = string
      business_unit = string
      environment   = string
      owner         = string
      application   = string
      description   = string
    })
  }))

  # ----------------------------------------------------------
  # SUBNET VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.ec2_instances :
      trimspace(v.subnet) != ""
    ])

    error_message = "subnet cannot be empty."
  }

  # ----------------------------------------------------------
  # VPC ID VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.ec2_instances :
      trimspace(v.vpc_id) == "" ||
      can(regex("^vpc-[a-f0-9]+$", trimspace(v.vpc_id)))
    ])

    error_message = "vpc_id must be empty or a valid VPC ID."
  }

  # ----------------------------------------------------------
  # OS TYPE VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.ec2_instances :
      contains(["linux", "windows"], v.os_type)
    ])

    error_message = "os_type must be linux or windows."
  }

  # ----------------------------------------------------------
  # AMI ID VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.ec2_instances :
      can(regex("^ami-[a-f0-9]+$", v.ami_id))
    ])

    error_message = "ami_id must be a valid AMI ID."
  }

  # ----------------------------------------------------------
  # INSTANCE REGION VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for k, v in var.ec2_instances :
      v.region == null ||
      v.region == "" ||
      can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", v.region))
    ])

    error_message = "Instance region must be blank or a valid AWS region."
  }

  # ----------------------------------------------------------
  # DATA VOLUME DEVICE VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue(flatten([
      for v in var.ec2_instances : [
        for d in (v.data_volumes == null ? [] : v.data_volumes) :
        can(regex(
          v.os_type == "windows" ? "^xvd[f-p]$" : "^xvd[b-p]$",
          d.device
        )) if d.device != null && d.device != ""
      ]
    ]))

    error_message = "device: Linux xvdb-xvdp, Windows xvdf-xvdp."
  }

  # ----------------------------------------------------------
  # DUPLICATE DEVICE VALIDATION
  # ----------------------------------------------------------

  validation {
    condition = alltrue([
      for v in var.ec2_instances :
      length(distinct([
        for i, d in (v.data_volumes == null ? [] : v.data_volumes) :
        d.device != null && d.device != "" ?
        d.device :
        "xvd${substr(
          v.os_type == "windows" ?
          "fghijklmnop" :
          "bcdefghijklmnop",
          i,
          1
        )}"
      ])) == length(v.data_volumes == null ? [] : v.data_volumes)
    ])

    error_message = "Duplicate device names are not allowed within an instance."
  }
}


# ============================================================
# EC2 DEFAULT VOLUME TYPE
# ============================================================

variable "default_volume_type" {
  description = "Default EBS data volume type"
  type        = string
  default     = "gp3"
}


# ============================================================
# EC2 NETWORK RESOLUTION
# ============================================================

variable "network" {
  description = "Resolved network details for each EC2 instance"

  type = map(object({
    vpc_id             = string
    subnet_id          = string
    security_group_ids = list(string)
    error              = string
  }))

  validation {
    condition = alltrue(flatten([
      for n in var.network : [
        for id in n.security_group_ids :
        can(regex("^sg-[a-f0-9]+$", id))
      ]
    ]))

    error_message = "Each security group ID must be valid."
  }
}

