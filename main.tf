
module "vpc-aws-endpoint" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-vpc-endpoint?ref=v2.2.0"

  # These are required for the Mlife MLServing capability to function
  endpoints = {
    "sagemaker.runtime" = {
      vpc_endpoint_type   = "Interface"
      private_dns_enabled = true
      subnet_ids          = { for snid in data.aws_subnet_ids.sharedservicesprivate.ids : snid => snid }
      security_group_ids  = { for sgid in data.aws_security_groups.lz_vpc_endpoint_sgs.ids : sgid => sgid }
    }
    "sagemaker.api" = {
      vpc_endpoint_type   = "Interface"
      private_dns_enabled = true
      subnet_ids          = { for snid in data.aws_subnet_ids.sharedservicesprivate.ids : snid => snid }
      security_group_ids  = { for sgid in data.aws_security_groups.lz_vpc_endpoint_sgs.ids : sgid => sgid }
    }
  }
  required_tags = local.legacy_required_tags
}
