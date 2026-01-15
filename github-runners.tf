module "github_runner_role" {
  source        = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-iam-role?ref=v0.11.0"
  description   = "An IAM role that allows an EKS cluster identity to assume tfinit roles."
  name_suffix   = "ghrunner"
  required_tags = local.required_tags

  assume_role_config = {
    default = {
      type        = "Federated"
      actions     = ["sts:AssumeRoleWithWebIdentity"]
      identifiers = [data.aws_iam_openid_connect_provider.main.arn]
      conditions = {
        sub = {
          test     = "StringEquals"
          variable = "${split("https://", data.aws_eks_cluster.main.identity.0.oidc.0.issuer)[1]}:sub"
          values   = ["system:serviceaccount:mlife-iac:ghrunner-default"]
        }
      }
    }
  }

  role_policies = {
    allowAssumeRole = {
      actions = ["sts:AssumeRoleWithWebIdentity"]
      resources = [
        "arn:aws:iam::050061447862:role/mlife-datastreaming-us-east-1-ops-tfinit-65e3-role",
        "arn:aws:iam::050061447862:role/mlife-terratest-us-east-1-ops-tfinit-06d4-role",
      ]
    }
  }
}
