locals {
  required_tags = merge(
    local.legacy_required_tags,
    {
      CapabilityName = "iac"
    }
  )

  legacy_required_tags = {
    CostCenter           = "CR61244.145"
    Environment          = "eu"
    ProductName          = "mlife"
    CapabilityName       = null
    OwnerEmail           = "dl.pcsdx@medtronic.com"
    OwnerName            = "Mlife PCS-DX"
    DeploymentRepository = "mlife-terraform-core-infrastructure"
  }

  # Merge these tags into all resource and module tags that may also have
  # tags unique to those resources
  default_additional_tags = {
    # Tag all resources with the repo name and file path to make it clear these
    # are managed in a different repository than the standard
    # mlife-sharedservices-environments
    DeploymentRepo = "mlife-terraform-core-infrastructure"
    DeploymentTool = "terraform" # This value is also configured within modules

    # AWS Migration Acceleration Program Tag
    map-migrated = "d-server-02618do6av8xyb"
  }

  region     = data.aws_region.current.name
  account_id = data.aws_caller_identity.current.id

  #used for the SES (only in dev)
  dev_region     = "us-east-1"
  dev_account_id = "895940838762"

  environment = "eu"

  elastic_cloud_ingress_cidr_blocks = concat(
    data.aws_vpc.default.cidr_block_associations[*].cidr_block,
    ["10.29.137.0/24"]
  )
}
