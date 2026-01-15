# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region
data "aws_region" "current" {}

data "aws_partition" "current" {}

data "aws_caller_identity" "current" {}

data "aws_iam_roles" "infra_engineer_sso" {
  name_regex  = "AWSReservedSSO_InfraEngineer-.*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

data "aws_iam_roles" "operations_sso" {
  name_regex  = "AWSReservedSSO_Operations-.*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

# locate the default VPC for this account... the one connected back to MDT
data "aws_vpc" "default" {
  filter {
    name   = "tag:Name"
    values = ["LZ-DefaultVPC"]
  }
}

data "aws_vpc" "default_carelink" {
  provider = aws.carelink-eu
  filter {
    name   = "tag:Name"
    values = ["LZ-DefaultVPC"]
  }
}

data "aws_security_groups" "lz_vpc_endpoint_sgs" {
  filter {
    name   = "tag:Name"
    values = ["LZ-VPCEndpoint"]
  }
}

data "aws_subnet_ids" "default_app" {
  vpc_id = data.aws_vpc.default.id
  filter {
    name = "tag:Name"

    values = [
      "App subnet 1A",
      "App subnet 2A",
    ]
  }
}

data "aws_subnet_ids" "sharedservicesprivate" {
  vpc_id = data.aws_vpc.default.id
  filter {
    name = "tag:Name"
    values = [
      "SharedServicesprivate *"
    ]
  }
}

data "aws_route53_zone" "internal" {
  name         = "${local.legacy_required_tags.Environment}.mlife"
  private_zone = true
}

data "aws_eks_cluster" "main" {
  name = "${local.legacy_required_tags.Environment}-mlife"
}

data "aws_iam_openid_connect_provider" "main" {
  url = data.aws_eks_cluster.main.identity[0].oidc[0].issuer
}

data "aws_route53_resolver_endpoint" "outbound" {
  filter {
    name   = "Name"
    values = ["InfobloxOutbound"]
  }

  filter {
    name   = "HostVPCId"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_subnet_ids" "mlife_app" {
  vpc_id = data.aws_vpc.default.id
  filter {
    name   = "tag:Name"
    values = ["MLifeApps*"]
  }
}

data "aws_subnet" "mlife_app" {
  for_each = toset(data.aws_subnet_ids.mlife_app.ids)
  id       = each.value
}

#elastic cloud
data "aws_vpc_endpoint_service" "elastic_cloud" {
  service_name = "com.amazonaws.vpce.eu-central-1.vpce-svc-081b2960e915a0861"
}

data "aws_subnets" "elastic-cloud-app-subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name = "tag:Name"
    values = [
      "App subnet 1",
      "App subnet 2",
      "App subnet 3",
    ]
  }
  filter {
    name = "availability-zone-id"
    values = [
      "euc1-az1",
      "euc1-az2",
      "euc1-az3",
    ]
  }
}
