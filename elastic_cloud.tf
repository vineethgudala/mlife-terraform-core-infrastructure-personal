module "elastic_cloud_default_sg" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-security-group?ref=v0.4.2"

  name_suffix   = "elastic_cloud_default"
  description   = "Default SG for elastic cloud"
  required_tags = local.required_tags

  rules = {
    https = {
      type        = "ingress"
      from_port   = 443
      protocol    = "tcp"
      cidr_blocks = local.elastic_cloud_ingress_cidr_blocks
    }
    elastic = {
      type        = "ingress"
      from_port   = 9243
      protocol    = "tcp"
      cidr_blocks = local.elastic_cloud_ingress_cidr_blocks
    }
    logstash = {
      type        = "ingress"
      from_port   = 9200
      protocol    = "tcp"
      cidr_blocks = local.elastic_cloud_ingress_cidr_blocks
    }
    all = {
      type      = "egress"
      from_port = 0
      to_port   = 0
      protocol  = -1
      cidr_blocks = [
        "0.0.0.0/0"
      ]
    }
  }
}

module "elastic_cloud_vpc_endpoint" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-vpc-endpoint.git?ref=v2.7.0"

  endpoints = {
    "com.amazonaws.vpce.eu-central-1.vpce-svc-081b2960e915a0861" = {

      aws_service         = false
      private_dns_enabled = false

      security_group_ids = {
        "default_vpc_endpoint_sg" = module.elastic_cloud_default_sg.security_group_id
      }
      subnet_ids = {
        for snid in data.aws_subnets.elastic-cloud-app-subnets.ids : snid => snid
      }
      vpc_endpoint_type = "Interface"
    }
  }

  required_tags = local.required_tags
}


# aws_route53 vpc association for EU account
resource "aws_route53_zone_association" "elastic_cloud" {

  vpc_id  = data.aws_vpc.default.id
  zone_id = "Z07968172SQJREN2GCNDC" # in cvg-ops-mdt account

}
# aws_route53 vpc association for carelink
resource "aws_route53_zone_association" "elastic_cloud_carelink" {
  vpc_id  = data.aws_vpc.default_carelink.id
  zone_id = "Z05454582PCVLQPJFZIJK" # in cvg-ops-mdt account
}
