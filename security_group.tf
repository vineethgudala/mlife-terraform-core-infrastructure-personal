module "datasync_agent_sg" {
  source          = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-security-group?ref=v0.4.2"
  additional_tags = local.default_additional_tags
  name_suffix     = "dl-datasync-agent"
  required_tags   = local.required_tags
  description     = "Security group for datasync agent to access hdp"
  rules = {
    dm = {
      type      = "egress"
      from_port = 0
      #to_port   = 0
      protocol = "-1"
      cidr_blocks = [
        "100.64.0.0/16", data.aws_vpc.default.cidr_block
      ]
    }

    datasync_in = {
      type        = "ingress"
      from_port   = 1024
      to_port     = 1064
      protocol    = "tcp"
      cidr_blocks = [for s in data.aws_subnet.mlife_app : s.cidr_block]
    }

    http_in = {
      type        = "ingress"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [for s in data.aws_subnet.mlife_app : s.cidr_block]
    }

    https_in = {
      type        = "ingress"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [for s in data.aws_subnet.mlife_app : s.cidr_block]
    }

  }
}
