# ------------------------------------------------------------------------------
# Dynatrace API Token Secret
# ------------------------------------------------------------------------------
module "dynatrace_token_secret" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-secrets-manager?ref=v0.3.0"

  description   = "Secret to store Dynatrace API token for Terraform pipelines"
  kms_key_id    = module.dynatrace_token_key.kms_key_id
  name_suffix   = "dynatrace-token"
  required_tags = local.legacy_required_tags
  additional_tags = {
    OwnerEmail           = "dl.carelinkart-x-opsteam@medtronic.com"
    OwnerName            = "X-Ops"
    CapabilityName       = "obsrv"
    DeploymentRepository = "mlife-terraform-core-infrastructure"
    TerraformProvider    = "dynatrace"
  }

  resource_policy_statements = {
    SecretOwner = {
      actions   = ["secretsmanager:*"]
      resources = ["*"]
      principals = {
        AWS = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        ]
      }
    }
    SecretManagers = {
      actions = [
        "secretsmanager:DescribeSecret",
        "secretsmanager:PutSecretValue",
        "secretsmanager:GetSecretValue",
      ]
      resources = ["*"]
      principals = {
        AWS = concat(
          tolist(data.aws_iam_roles.operations_sso.arns),
          tolist(data.aws_iam_roles.infra_engineer_sso.arns),
        )
      }
    }
  }
}
