# ------------------------------------------------------------------------------
# Carelink Routing
# ------------------------------------------------------------------------------
# Route carelink DNS directly to the carelink accounts instead of the on-prem
# resolvers first.
# ------------------------------------------------------------------------------
locals {
  carelink_resolution = {
    "default" = {
      domain_name          = "carelink2.medtronic.com"
      name                 = "carelink2_medtronic_com"
      resolver_endpoint_id = data.aws_route53_resolver_endpoint.outbound.resolver_endpoint_id
      vpc_id               = data.aws_vpc.default.id

      targets = {
        "awsde1dc113" = "10.178.158.29"
        "awsde1dc114" = "10.178.158.116"
      }
    }
  }
}

resource "aws_route53_resolver_rule" "carelink" {
  for_each = local.carelink_resolution

  domain_name          = each.value.domain_name
  name                 = each.value.name
  rule_type            = "FORWARD"
  resolver_endpoint_id = each.value.resolver_endpoint_id

  tags = merge(
    local.required_tags,
    {
      Name = each.value.name
    },
  )

  dynamic "target_ip" {
    for_each = each.value.targets

    content {
      ip = target_ip.value
    }
  }
}

resource "aws_route53_resolver_rule_association" "carelink" {
  for_each = local.carelink_resolution

  resolver_rule_id = aws_route53_resolver_rule.carelink[each.key].id
  vpc_id           = each.value.vpc_id
}
