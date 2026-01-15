# ------------------------------------------------------------------------------
# Dynatrace API Token Key
# ------------------------------------------------------------------------------
module "dynatrace_token_key" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-kms-key?ref=v0.4.0"

  description   = "KMS key for encrypting the dynatrace API tokens stored in secrets manager"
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
    # Account root gets full permission to key
    SecretOwner = {
      actions   = ["kms:*"]
      resources = ["*"]

      principals = {
        AWS = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        ]
      }
    }

    # Delegate rights for using the key to decrypt secrets
    SecretManagers = {
      actions = [
        "kms:Decrypt",
        "kms:GenerateDataKey",
      ]
      resources = ["*"]

      principals = {
        AWS = concat(
          # Operations Role ARN
          tolist(data.aws_iam_roles.operations_sso.arns),
          # infra engineer role ARN
          tolist(data.aws_iam_roles.infra_engineer_sso.arns),
        )
      }

      conditions = {
        StringLike = {
          "kms:ViaService" = [
            "secretsmanager.*.amazonaws.com"
          ]
        }
      }
    }
  }
}

# ------------------------------------------------------------------------------
# Confluent Cloud Provider Secrets
# ------------------------------------------------------------------------------
module "mlife_architects_key" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-kms-key?ref=v0.4.0"

  description = "KMS key for encrypting the mlife architects secrets for Confluent resource management"
  name_suffix = "confluent"
  required_tags = merge(local.legacy_required_tags,
    {
      OwnerEmail           = "dl.carelinkart-architects@medtronic.com"
      OwnerName            = "Mlife Architect"
      CapabilityName       = "architect"
      DeploymentRepository = "mlife-terraform-core-infrastructure"
    },
  )
  additional_tags = {
    TerraformProvider = "Confluent"
  }

  resource_policy_statements = {
    # Account root gets full permission to key
    SecretOwner = {
      actions   = ["kms:*"]
      resources = ["*"]

      principals = {
        AWS = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        ]
      }
    }

    # Delegate rights for using the key to decrypt secrets
    SecretManagers = {
      actions = [
        "kms:Decrypt",
        "kms:GenerateDataKey",
      ]
      resources = ["*"]

      principals = {
        AWS = concat(
          # InfraEngineer role ARN
          tolist(data.aws_iam_roles.infra_engineer_sso.arns),
        )
      }

      conditions = {
        StringLike = {
          "kms:ViaService" = [
            "secretsmanager.*.amazonaws.com"
          ]
        }
      }
    }
  }
}
