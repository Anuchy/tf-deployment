# DEFAULT PROVIDER REGION
variable "aws_region" {
  description = "Default AWS region for the provider"
  type        = string
}

############################################################################
# S3 BUCKETS (map format - ek se jyada bucket / alag alag region)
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

  validation {
    condition     = alltrue([for k, v in var.buckets : can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", v.region))])
    error_message = "region must be a valid AWS region such as ap-southeast-2."
  }

  validation {
    condition = alltrue([for k, v in var.buckets :
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", v.name)) &&
      length(v.name) + (v.unique_suffix ? 9 : 0) >= 3 &&
      length(v.name) + (v.unique_suffix ? 9 : 0) <= 63
    ])
    error_message = "Bucket name: lowercase letters/numbers/hyphens/dots, total 3-63 chars (random suffix ke 9 chars bhi gine jaate hain)."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : contains(["", "private", "public-read", "public-read-write", "authenticated-read", "log-delivery-write"], v.acl)])
    error_message = "acl must be \"\" (ACLs disabled) or one of: private, public-read, public-read-write, authenticated-read, log-delivery-write."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : contains(["SSE-S3", "SSE-KMS"], v.encryption.type)])
    error_message = "encryption.type must be SSE-S3 or SSE-KMS."
  }

  validation {
    condition = alltrue(flatten([for k, v in var.buckets : [
      for r in v.lifecycle.rules : contains(["", "STANDARD_IA", "ONEZONE_IA", "INTELLIGENT_TIERING", "GLACIER_IR", "GLACIER", "DEEP_ARCHIVE"], r.storage_class)
    ]]))
    error_message = "lifecycle storage_class must be empty or one of: STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER_IR, GLACIER, DEEP_ARCHIVE."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : !v.lifecycle.enabled || length(v.lifecycle.rules) > 0])
    error_message = "lifecycle.enabled = true ho to lifecycle.rules me kam se kam ek rule dena zaroori hai."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : !v.cors.enabled || length(v.cors.rules) > 0])
    error_message = "cors.enabled = true ho to cors.rules me kam se kam ek rule dena zaroori hai."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : v.policy == "" || can(jsondecode(v.policy))])
    error_message = "policy must be empty or a valid JSON string."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : !v.logging.enabled || v.logging.target != ""])
    error_message = "logging.enabled = true ho to logging.target (bucket key ya bucket name) dena zaroori hai."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : !v.website.enabled || v.website.index != ""])
    error_message = "website.enabled = true ho to website.index dena zaroori hai."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : v.replication.dest_account_id == "" || can(regex("^[0-9]{12}$", v.replication.dest_account_id))])
    error_message = "replication.dest_account_id must be empty or exactly 12 digits."
  }

  validation {
    condition     = alltrue([for k, v in var.buckets : contains(["STANDARD", "STANDARD_IA", "ONEZONE_IA", "INTELLIGENT_TIERING", "GLACIER_IR", "GLACIER", "DEEP_ARCHIVE"], v.replication.storage_class)])
    error_message = "replication.storage_class must be one of: STANDARD, STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER_IR, GLACIER, DEEP_ARCHIVE."
  }

  validation {
    condition = alltrue([for k, v in var.buckets : !v.replication.enabled || (
      v.versioning &&
      (v.replication.dest_key != "" ?
        (v.replication.dest_arn == "" && v.replication.dest_key != k && try(var.buckets[v.replication.dest_key].versioning, false)) :
      v.replication.dest_arn != "")
    )])
    error_message = "Replication ke liye: source me versioning = true, aur dest_key (same tfvars ka dusra bucket, versioning = true) YA dest_arn (external bucket) me se sirf ek dena zaroori hai."
  }
}