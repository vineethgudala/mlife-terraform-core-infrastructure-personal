module "ecr-endpoint" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-vpc-endpoint.git?ref=v2.6.0"

  endpoints = {
    "ecr.api" = {
      vpc_endpoint_type   = "Interface"
      private_dns_enabled = true
      subnet_ids          = { for snid in data.aws_subnet_ids.default_app.ids : snid => snid }
      security_group_ids  = { for sgid in data.aws_security_groups.lz_vpc_endpoint_sgs.ids : sgid => sgid }
    }
    "ecr.dkr" = {
      vpc_endpoint_type   = "Interface"
      private_dns_enabled = true
      subnet_ids          = { for snid in data.aws_subnet_ids.default_app.ids : snid => snid }
      security_group_ids  = { for sgid in data.aws_security_groups.lz_vpc_endpoint_sgs.ids : sgid => sgid }
    }
  }
  required_tags = local.legacy_required_tags
}

module "datasync-endpoint" {
  source          = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-vpc-endpoint.git?ref=v2.6.1"
  required_tags   = local.legacy_required_tags
  additional_tags = local.default_additional_tags

  endpoints = {
    "datasync" = {
      vpc_endpoint_type   = "Interface"
      private_dns_enabled = true
      subnet_ids          = { for snid in data.aws_subnet_ids.mlife_app.ids : snid => snid }
      security_group_ids  = merge({ for sgid in data.aws_security_groups.lz_vpc_endpoint_sgs.ids : sgid => sgid }, { "${module.datasync_agent_sg.security_group_id}" : "${module.datasync_agent_sg.security_group_id}" })
    }
  }
}