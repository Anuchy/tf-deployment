
############################################################################
# Default VPC - Singapore region (provider region ap-southeast-1)
############################################################################

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

data "aws_subnet" "all" {
  for_each = toset(data.aws_subnets.default.ids)
  id       = each.value
}

############################################################################
# Resolve VPC, subnet and security groups for each instance
############################################################################

locals {
  requested = {
    for k, v in var.ec2_instances : k => {
      region    = coalesce(v.region, var.default_region)
      spec      = trimspace(v.subnet)
      vpc_input = trimspace(v.vpc_id)
      is_id     = can(regex("^subnet-[a-f0-9]+$", trimspace(v.subnet)))
      is_index  = can(regex("^[0-9]+$", trimspace(v.subnet)))
    }
  }

  # Use provided VPC ID, otherwise Singapore Default VPC
  instance_vpc = {
    for k, q in local.requested : k => (
      q.vpc_input != "" ? q.vpc_input : data.aws_vpc.default.id
    )
  }

  vpc_subnets = {
    for k, q in local.requested : k => [
      for id, s in data.aws_subnet.all : s
      if s.vpc_id == local.instance_vpc[k]
    ]
  }

  # Subnets sorted by Name tag for numeric index lookup
  index_pool = {
    for k, q in local.requested : k => [
      for s in sort([
        for subnet in local.vpc_subnets[k] :
        "${lookup(subnet.tags, "Name", "")}|${subnet.id}"
      ]) : split("|", s)[1]
    ]
  }

  subnet_matches = {
    for k, q in local.requested : k => (
      q.is_id ? [
        for s in local.vpc_subnets[k] : s.id
        if s.id == q.spec
      ] :
      q.is_index ? try([local.index_pool[k][tonumber(q.spec)]], []) :
      [
        for s in local.vpc_subnets[k] : s.id
        if lookup(s.tags, "Name", "") == q.spec
      ]
    )
  }

  sg_lookup = toset(flatten([
    for k, v in var.ec2_instances : [
      for sg in v.security_groups :
      "${local.instance_vpc[k]}|${sg}"
    ]
  ]))

  network = {
    for k, q in local.requested : k => {
      vpc_id = local.instance_vpc[k]

      subnet_id = length(local.subnet_matches[k]) == 1 ? (
        local.subnet_matches[k][0]
      ) : null

      security_group_ids = [
        for sg in var.ec2_instances[k].security_groups :
        data.aws_security_group.sg["${local.instance_vpc[k]}|${sg}"].id
      ]

      error = (
        length(local.subnet_matches[k]) == 1 ? "" :
        "${k}: subnet '${q.spec}' VPC ${local.instance_vpc[k]} me ${length(local.subnet_matches[k]) == 0 ? "nahi mila" : "multiple matches mile"}. Available subnets: ${join(", ", [for s in local.vpc_subnets[k] : "${lookup(s.tags, "Name", "(no name)")}=${s.id}"])}"
      )
    }
  }

  ############################################################################
  # Key pairs - automatically generated per instance
  ############################################################################

  instance_keys = {
    for k, v in var.ec2_instances : k => {
      key_name = coalesce(v.key_name, k)
      region   = coalesce(v.region, var.default_region)
    }
  }

  key_pairs = {
    for id in toset([
      for ik in local.instance_keys :
      "${ik.region}|${ik.key_name}"
    ]) : id => {
      region   = split("|", id)[0]
      key_name = split("|", id)[1]
    }
  }
}

############################################################################
# Security Group lookup in Default VPC
############################################################################

data "aws_security_group" "sg" {
  for_each = local.sg_lookup

  vpc_id = split("|", each.value)[0]

  filter {
    name   = "group-name"
    values = [split("|", each.value)[1]]
  }
}

############################################################################
# EC2 Key Pair Module
############################################################################

module "ec2_key" {
  source = "git::https://github.com/Anuchy/tf-modules.git//modules/EC2/KEY?ref=main"

  ec2_keys = local.key_pairs
}

############################################################################
# EC2 Instance Module
############################################################################

module "ec2_instances" {
  source = "git::https://github.com/Anuchy/tf-modules.git//modules/EC2/INSTANCE?ref=main"

  default_region      = var.default_region
  ec2_instances       = var.ec2_instances
  default_volume_type = var.default_volume_type

  network = local.network

  depends_on = [module.ec2_key]
}

